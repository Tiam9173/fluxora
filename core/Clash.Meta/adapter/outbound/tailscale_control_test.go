//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"errors"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/tailscale/ipn"
	"github.com/metacubex/tailscale/ipn/ipnstate"
	"net"
	"net/netip"
	"os"
	"sync"
	"testing"
	"time"
)

func TestTailnetManagedPreferencesClearRetiredExit(t *testing.T) {
	disabled := false
	for _, exit := range []string{"", "100.64.1.9"} {
		prefs := ipn.Prefs{ExitNodeID: "old-exit", ExitNodeIP: netip.MustParseAddr("100.64.1.8"), CorpDNS: true, RouteAll: true}
		mask, err := buildTailscaleMaskedPrefs(TailscaleOption{MeshID: "fixture", ExitNode: exit, AcceptRoutes: &disabled})
		if err != nil {
			t.Fatal(err)
		}
		prefs.ApplyEdits(mask)
		if prefs.ExitNodeID != "" || prefs.ExitNodeIP.IsValid() || prefs.AutoExitNode != "" {
			t.Fatal("retired exit survived managed config reload", prefs.ExitNodeID, prefs.ExitNodeIP)
		}
		if prefs.CorpDNS || prefs.RouteAll {
			t.Fatal("managed preferences enabled DNS takeover or unselected routes")
		}
	}
}

type meshPacketFixture struct {
	net.PacketConn
	writes int
}

func (p *meshPacketFixture) WriteTo(data []byte, _ net.Addr) (int, error) {
	p.writes++
	return len(data), nil
}

func TestTailnetDestinationsAndCancellation(t *testing.T) {
	enabled := true
	ctx, cancel := context.WithCancel(context.Background())
	tscale := &Tailscale{ctx: ctx, cancel: cancel,
		option:      TailscaleOption{MeshID: "fixture", AcceptRoutes: &enabled},
		meshSubnets: []netip.Prefix{netip.MustParsePrefix("192.168.44.0/24")}}
	for ip, want := range map[string]bool{"100.64.1.1": true, "fd7a:115c:a1e0::1": true, "192.168.44.5": true, "192.168.45.5": false, "8.8.8.8": false, "127.0.0.1": false} {
		if got := tscale.meshDestinationAllowed(netip.MustParseAddr(ip)); got != want {
			t.Fatal(ip, got)
		}
	}
	packet := &meshPacketFixture{}
	c := &meshPacketConn{PacketConn: packet, allowed: tscale.meshDestinationAllowed}
	if _, err := c.WriteTo([]byte{1}, net.UDPAddrFromAddrPort(netip.MustParseAddrPort("100.64.1.1:9"))); err != nil {
		t.Fatal(err)
	}
	if _, err := c.WriteTo([]byte{1}, net.UDPAddrFromAddrPort(netip.MustParseAddrPort("8.8.8.8:9"))); err == nil || packet.writes != 1 {
		t.Fatal("UDP escaped selected route")
	}
	operation, finish := tscale.operationContext(context.Background())
	defer finish()
	cancel()
	select {
	case <-operation.Done():
	case <-time.After(time.Second):
		t.Fatal("runtime stop did not cancel operation")
	}
}

func TestTailnetFixedExitDoesNotReportConnectedWhenUnavailable(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	f := &tailnetClientFixture{status: &ipnstate.Status{BackendState: "Running", TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.1.1")}}}
	ts := &Tailscale{ctx: ctx, cancel: cancel, option: TailscaleOption{MeshID: "fixture", ExitNode: "100.64.1.9"}}
	ts.controlClient = func() (tailnetLocalClient, error) { return f, nil }
	ts.serverStarted.Store(true)
	s, err := ts.MeshCommand(ctx, "status")
	if err != nil || s.Error != "exitUnavailable" || s.State != "failed" {
		t.Fatal(s, err)
	}
}

type tailnetClientFixture struct {
	mu            sync.Mutex
	status        *ipnstate.Status
	login, logout int
	failure       error
}

func (f *tailnetClientFixture) Status(context.Context) (*ipnstate.Status, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	copy := *f.status
	return &copy, f.failure
}
func (f *tailnetClientFixture) StartLoginInteractive(context.Context) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.login++
	return f.failure
}
func (f *tailnetClientFixture) Logout(context.Context) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.logout++
	return f.failure
}
func TestTailnetManualRetryAfterStartupFailure(t *testing.T) {
	for _, op := range []string{"start", "login"} {
		t.Run(op, func(t *testing.T) {
			ctx := context.Background()
			base := NewBase(BaseOption{Name: "fixture", Type: C.Tailscale})
			failure := errors.New("fixture startup failure")
			created := 0
			p, err := newManagedMesh(base, "2a885cae-0f02-46c2-a338-f910dc135397", t.TempDir(), func(path string) (ProxyAdapter, error) {
				created++
				lifetime, cancel := context.WithCancel(ctx)
				ts := &Tailscale{Base: base, ctx: lifetime, cancel: cancel, option: TailscaleOption{StateDir: path, MeshID: "fixture"}}
				ts.startOnce.Do(func() {
					if created == 1 {
						ts.startErr = failure
					} else {
						ts.serverStarted.Store(true)
					}
				})
				ts.controlClient = func() (tailnetLocalClient, error) {
					return &tailnetClientFixture{status: &ipnstate.Status{BackendState: "NeedsMachineAuth"}}, nil
				}
				return ts, nil
			})
			if err != nil {
				t.Fatal(err)
			}
			m := p.(*managedMesh)
			defer m.Close()
			if err := m.SetMeshRunning(ctx, true); err != nil {
				t.Fatal(err)
			}
			if _, err := m.MeshCommand(ctx, op); !errors.Is(err, failure) || created != 1 {
				t.Fatal("startup failure was lost or retried automatically", err)
			}
			if err := m.SetMeshRunning(ctx, true); err != nil {
				t.Fatal(err)
			}
			if s, err := m.MeshCommand(ctx, op); err != nil || created != 2 || s.State != "needsApproval" {
				t.Fatal("manual retry retained failed runtime", err, created, s.State)
			}
		})
	}
}

func TestTailnetControlStatesAndReadOnly(t *testing.T) {
	for _, item := range []struct{ raw, want string }{{"Starting", "connecting"}, {"NeedsLogin", "needsLogin"}, {"NeedsMachineAuth", "needsApproval"}, {"Running", "connected"}, {"Stopped", "disconnected"}, {"unexpected", "failed"}} {
		status := tailnetStatus(&ipnstate.Status{BackendState: item.raw, TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.1.1")}, AuthURL: "javascript:unsafe"})
		if status.State != item.want || status.LoginURL != "" {
			t.Fatal(status)
		}
	}
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	tscale := &Tailscale{ctx: ctx, cancel: cancel, option: TailscaleOption{StateDir: t.TempDir(), MeshID: "fixture", AuthKey: "fixture-key"}}
	fixture := &tailnetClientFixture{status: &ipnstate.Status{BackendState: "NeedsLogin", AuthURL: "https://fixture.invalid/authorize"}}
	tscale.controlClient = func() (tailnetLocalClient, error) { return fixture, nil }
	if s, e := tscale.MeshCommand(ctx, "status"); e != nil || s.State != "disconnected" {
		t.Fatal(s, e)
	}
	if entries, _ := os.ReadDir(tscale.option.StateDir); len(entries) != 0 {
		t.Fatal("read created identity")
	}
	tscale.startOnce.Do(func() {}) // substitute only the network runtime startup boundary
	tscale.serverStarted.Store(true)
	if s, e := tscale.MeshCommand(ctx, "login"); e != nil || s.LoginURL != fixture.status.AuthURL || fixture.login != 1 {
		t.Fatal(s, e)
	}
	if _, e := tscale.MeshCommand(ctx, "logout"); e != nil || fixture.logout != 1 {
		t.Fatal(e)
	}
	auth, e := mesh.ReadAuthState(tscale.option.StateDir)
	if e != nil || !auth.LoggedOut || auth.EffectiveKey("fixture-key") != "" {
		t.Fatal(auth, e)
	}
	fixture.status.AuthURL = ""
	short, stop := context.WithTimeout(ctx, 5*time.Millisecond)
	defer stop()
	if _, e := tscale.MeshCommand(short, "login"); !errors.Is(e, context.DeadlineExceeded) {
		t.Fatal(e)
	}
	cancel()
	if _, e := tscale.MeshCommand(ctx, "login"); !errors.Is(e, context.Canceled) {
		t.Fatal(e)
	}
}
