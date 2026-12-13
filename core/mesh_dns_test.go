//go:build with_gvisor && !no_tailscale && !no_easytier

package main

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"sync"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/dns"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/tunnel"
	D "github.com/miekg/dns"
)

type meshDNSFixture struct {
	C.ProxyAdapter
	id uint16
}

func (p *meshDNSFixture) ExchangeDNS(ctx context.Context, q *D.Msg) (*D.Msg, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	r := new(D.Msg).SetReply(q)
	r.Id = p.id
	return r, nil
}

func meshDNSConfig(t *testing.T, kind string, provider bool) []byte {
	t.Helper()
	node := map[string]any{"name": "home", "type": kind, "state-dir": "mesh-test/home"}
	if kind == "easytier" {
		node["network-name"] = "fixture"
		node["network-secret"] = "test-only"
		node["peers"] = []string{"tcp://127.0.0.1:9"}
	}
	raw := map[string]any{"proxies": []any{node}, "rules": []string{"MATCH,DIRECT"}, "dns": map[string]any{"enable": false}, "profile": map[string]any{"store-selected": false, "store-fake-ip": false}}
	if provider {
		raw["proxy-providers"] = map[string]any{"remote": map[string]any{"type": "inline", "payload": []any{node}}}
	}
	b, err := json.Marshal(raw)
	if err != nil {
		t.Fatal(err)
	}
	return b
}

func closeMeshCandidate(cfg *config.Config) {
	cfg.CloseMeshCandidates()
}

// Retains both assertions from registry-repro/registry_test.go. Construction no
// longer registers anything; the public committed proxy table is the owner.
func TestValidationRegistrationMustPreserveLiveResolver(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	for _, kind := range []string{"tailscale", "easytier"} {
		t.Run(kind, func(t *testing.T) {
			raw := meshDNSConfig(t, kind, false)
			live, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			defer live.CloseMeshCandidates()
			live.Proxies["home"] = adapter.NewProxy(&meshDNSFixture{live.Proxies["home"].Adapter(), 1})
			tunnel.UpdateProxies(live.Proxies, live.Providers)
			query := func() {
				t.Helper()
				r, err := dns.ExchangeProxyDNS(context.Background(), live.Proxies["home"].Type(), "home", new(D.Msg))
				if err != nil || r.Id != 1 {
					t.Fatalf("live resolver displaced: %v %v", r, err)
				}
			}
			query()
			draft, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			query()
			draft.CloseMeshCandidates()
			query()
		})
	}
}

func TestMeshDNSSetupListenerFailureKeepsOwner(t *testing.T) {
	prepareConfigUpdateTest(t)
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	currentConfig, currentRawConfig = nil, nil
	raw := meshDNSConfig(t, "tailscale", false)
	path := filepath.Join(C.Path.HomeDir(), C.Path.Config())
	if err := os.WriteFile(path, raw, 0600); err != nil {
		t.Fatal(err)
	}
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	defer currentConfig.CloseMeshCandidates()
	accepted := currentConfig
	accepted.Proxies["home"] = adapter.NewProxy(&meshDNSFixture{accepted.Proxies["home"].Adapter(), 1})
	var candidate map[string]any
	_ = json.Unmarshal(raw, &candidate)
	// Rejected by option validation before any native TUN, route or DNS action.
	candidate["tun"] = map[string]any{"enable": true, "device": "fluxora-test", "auto-route": false, "include-uid-range": []string{"invalid"}}
	bad, _ := json.Marshal(candidate)
	if err := os.WriteFile(path, bad, 0600); err != nil {
		t.Fatal(err)
	}
	isRunning = true
	if err := setupConfig(defaultSetupParams()); err == nil {
		t.Fatal("invalid listener accepted")
	}
	if currentConfig != accepted || tunnel.LookupProxy("home") != accepted.Proxies["home"] {
		t.Fatal("failed listener published candidate DNS owner")
	}
}

// Actual application and validateConfig entry points, with DNS responses faked
// only at the adapter boundary. All listeners/TUN/updates/authentication are off.
func TestMeshDNSValidationAndApplicationOwnership(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	for _, item := range []struct {
		name string
		kind C.AdapterType
	}{{"tailscale", C.Tailscale}, {"easytier", C.EasyTier}} {
		t.Run(item.name, func(t *testing.T) {
			raw := meshDNSConfig(t, item.name, true)
			live, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			defer closeMeshCandidate(live)
			live.Proxies["home"] = adapter.NewProxy(&meshDNSFixture{live.Proxies["home"].Adapter(), 1})
			if err := hub.ApplyConfig(live); err != nil {
				t.Fatal(err)
			}
			query := func(want uint16) {
				t.Helper()
				q := new(D.Msg).SetQuestion("fixture.invalid.", D.TypeA)
				r, e := dns.ExchangeProxyDNS(context.Background(), item.kind, "home", q)
				if e != nil || r.Id != want {
					t.Fatalf("DNS owner: response=%v error=%v want=%d", r, e, want)
				}
			}
			query(1)
			if result := handleValidateConfig(&ValidateConfigParams{Data: string(raw)}); result != "" {
				t.Fatal(result)
			}
			query(1)
			candidate, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			closeMeshCandidate(candidate)
			query(1)
			var invalid map[string]any
			_ = json.Unmarshal(raw, &invalid)
			invalid["rules"] = []string{"INVALID,fixture,DIRECT"}
			bad, _ := json.Marshal(invalid)
			if handleValidateConfig(&ValidateConfigParams{Data: string(bad)}) == "" {
				t.Fatal("invalid candidate accepted")
			}
			query(1)
			failed, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			failed.Controller.ExternalController = "not-an-address"
			if hub.ApplyConfig(failed) == nil {
				t.Fatal("invalid application accepted")
			}
			closeMeshCandidate(failed)
			query(1)
			next, err := config.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			defer closeMeshCandidate(next)
			next.Proxies["home"] = adapter.NewProxy(&meshDNSFixture{next.Proxies["home"].Adapter(), 2})
			if err := hub.ApplyConfig(next); err != nil {
				t.Fatal(err)
			}
			closeMeshCandidate(live)
			query(2)
			ctx, cancel := context.WithCancel(context.Background())
			cancel()
			if _, err := dns.ExchangeProxyDNS(ctx, item.kind, "home", new(D.Msg)); !errors.Is(err, context.Canceled) {
				t.Fatal(err)
			}
			tunnel.UpdateProxies(map[string]C.Proxy{}, map[string]P.ProxyProvider{"remote": next.Providers["remote"]})
			if _, err := dns.ExchangeProxyDNS(context.Background(), item.kind, "home", new(D.Msg)); err == nil {
				t.Fatal("ambiguous provider became a top-level DNS owner")
			}
			if _, err := os.Stat(C.Path.Resolve("mesh-test/home")); !os.IsNotExist(err) {
				t.Fatalf("candidate created a persistent identity: %v", err)
			}
		})
	}
}

func TestMeshDNSConcurrentCandidatesAndCommit(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	raw := meshDNSConfig(t, "tailscale", false)
	live, err := config.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	defer closeMeshCandidate(live)
	live.Proxies["home"] = adapter.NewProxy(&meshDNSFixture{live.Proxies["home"].Adapter(), 1})
	tunnel.UpdateProxies(live.Proxies, nil)
	var wg sync.WaitGroup
	for n := 0; n < 8; n++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for i := 0; i < 8; i++ {
				candidate, err := config.Parse(raw)
				if err != nil {
					t.Error(err)
					return
				}
				closeMeshCandidate(candidate)
				r, err := dns.ExchangeProxyDNS(context.Background(), C.Tailscale, "home", new(D.Msg))
				if err != nil || r.Id != 1 {
					t.Errorf("candidate changed live resolver: %v %v", r, err)
				}
			}
		}()
	}
	for n := 0; n < 64; n++ {
		tunnel.UpdateProxies(live.Proxies, nil)
	}
	wg.Wait()
}

func TestManagedMeshCandidateAndServiceGate(t *testing.T) {
	oldHome := C.Path.HomeDir()
	// Parse a real managed candidate through a system-style ancestor alias.
	physical := t.TempDir()
	alias := filepath.Join(t.TempDir(), "data")
	if err := os.Symlink(physical, alias); err != nil {
		t.Fatal(err)
	}
	home := filepath.Join(alias, "app")
	if err := os.MkdirAll(home, 0700); err != nil {
		t.Fatal(err)
	}
	C.SetHomeDir(home)
	defer C.SetHomeDir(oldHome)
	var raw map[string]any
	_ = json.Unmarshal(meshDNSConfig(t, "tailscale", false), &raw)
	node := raw["proxies"].([]any)[0].(map[string]any)
	delete(node, "state-dir")
	node["mesh-id"] = "2a885cae-0f02-46c2-a338-f910dc135397"
	node["name"] = "mesh:" + node["mesh-id"].(string)
	parse := func() (*config.Config, error) { b, _ := json.Marshal(raw); return config.Parse(b) }
	candidate, err := parse()
	if err != nil {
		t.Fatal(err)
	}
	defer candidate.CloseMeshCandidates()
	if err := setMeshRunning(candidate, true); err != nil {
		t.Fatal(err)
	}
	if err := setMeshRunning(candidate, false); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(C.Path.HomeDir(), "mesh")); !os.IsNotExist(err) {
		t.Fatal("candidate/service gate created identity")
	}
	raw["proxy-providers"] = map[string]any{"conflict": map[string]any{"type": "inline", "payload": []any{node}}}
	if cfg, err := parse(); err == nil {
		cfg.CloseMeshCandidates()
		t.Fatal("provider accepted managed identity")
	}
}

func TestMeshReservedIdentityCannotBeOpenedByUnmanagedNode(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	for _, kind := range []string{"tailscale", "easytier"} {
		var raw map[string]any
		_ = json.Unmarshal(meshDNSConfig(t, kind, false), &raw)
		node := raw["proxies"].([]any)[0].(map[string]any)
		node["state-dir"] = "mesh/identities/2a885cae-0f02-46c2-a338-f910dc135397"
		data, _ := json.Marshal(raw)
		if cfg, err := config.Parse(data); err == nil {
			cfg.CloseMeshCandidates()
			t.Errorf("%s bypassed managed identity ownership", kind)
		}
	}
}
