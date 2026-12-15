//go:build with_mesh_easytier && with_gvisor && !no_tailscale && !no_easytier

package main

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/mesh"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/tunnel"
)

func managedEasyTierConfig() map[string]any {
	name := "mesh:" + controlFixtureID
	return map[string]any{
		"proxies":      []any{map[string]any{"name": name, "type": "easytier", "mesh-id": controlFixtureID, "network-name": "fixture", "network-secret": "synthetic-secret", "peers": []string{"tcp://127.0.0.1:1"}}},
		"proxy-groups": []any{map[string]any{"name": "one", "type": "select", "proxies": []string{name}}, map[string]any{"name": "two", "type": "select", "proxies": []string{name}}},
		"dns":          map[string]any{"enable": false}, "profile": map[string]any{"store-selected": false, "store-fake-ip": false}, "rules": []string{"MATCH,DIRECT"},
	}
}

func TestMeshEasyTierActualConfigTransaction(t *testing.T) {
	prepareConfigUpdateTest(t)
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	currentConfig, currentRawConfig = nil, nil
	raw := managedEasyTierConfig()
	data, _ := json.Marshal(raw)
	path := filepath.Join(C.Path.HomeDir(), C.Path.Config())
	if err := os.WriteFile(path, data, 0600); err != nil {
		t.Fatal(err)
	}
	if err := setupConfig(defaultSetupParams()); err != nil {
		t.Fatal(err)
	}
	defer currentConfig.CloseMeshCandidates()
	live := currentConfig
	name := "mesh:" + controlFixtureID
	node, ok := live.Proxies[name].Adapter().(mesh.Managed)
	if !ok || node.MeshID() != controlFixtureID {
		t.Fatal("parser did not create managed runtime")
	}
	for _, group := range []string{"one", "two"} {
		if live.Proxies[group].Unwrap(nil, false) != live.Proxies[name] {
			t.Fatal("group did not share runtime")
		}
	}
	if err := setupConfig(defaultSetupParams()); err != nil || currentConfig != live {
		t.Fatal("unchanged configuration rebuilt", err)
	}
	if err := hub.ApplyConfig(live); err == nil {
		t.Fatal("external reload bypassed owner")
	}
	for _, mutate := range []func(map[string]any){
		func(r map[string]any) { r["external-controller"] = "invalid-address" },
		func(r map[string]any) { r["proxies"].([]any)[0].(map[string]any)["dialer-proxy"] = "missing" },
		func(r map[string]any) { r["proxies"].([]any)[0].(map[string]any)["dialer-proxy"] = name },
		func(r map[string]any) { r["proxies"].([]any)[0].(map[string]any)["dialer-proxy"] = "one" },
	} {
		bad := managedEasyTierConfig()
		mutate(bad)
		encoded, _ := json.Marshal(bad)
		_ = os.WriteFile(path, encoded, 0600)
		if err := setupConfig(defaultSetupParams()); err == nil {
			t.Fatal("invalid candidate applied")
		}
		if currentConfig != live || tunnel.LookupProxy(name) != live.Proxies[name] {
			t.Fatal("failed candidate displaced live runtime")
		}
	}
	provider := managedEasyTierConfig()
	provider["proxy-providers"] = map[string]any{"remote": map[string]any{"type": "inline", "payload": provider["proxies"]}}
	provider["proxies"] = []any{}
	delete(provider, "proxy-groups")
	encoded, _ := json.Marshal(provider)
	if cfg, err := config.Parse(encoded); err == nil {
		cfg.CloseMeshCandidates()
		t.Fatal("provider may not own managed identity")
	} else if !strings.Contains(err.Error(), "unique top-level identity") {
		t.Fatalf("unexpected provider failure: %v", err)
	}
	if s, err := node.MeshCommand(context.Background(), "status"); err != nil || s.State != "disconnected" {
		t.Fatal(s, err)
	}
	if _, err := os.Stat(filepath.Join(C.Path.HomeDir(), "mesh")); !os.IsNotExist(err) {
		t.Fatal("config/status created persistent identity", err)
	}
}

func TestMeshEasyTierControlCapabilitiesAndFailedStart(t *testing.T) {
	oldProxies, oldProviders, oldRunning := tunnel.Proxies(), tunnel.Providers(), isRunning
	defer func() { tunnel.UpdateProxies(oldProxies, oldProviders); isRunning = oldRunning }()
	var capabilities mesh.Status
	if err := json.Unmarshal([]byte(handleMeshControl(`{"op":"capabilities"}`)), &capabilities); err != nil || !slices.Contains(capabilities.Protocols, "easytier") {
		t.Fatal(capabilities, err)
	}
	f := newControlFixture()
	f.Base = outbound.NewBase(outbound.BaseOption{Name: "mesh:" + controlFixtureID, Type: C.EasyTier})
	tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(f)}, nil)
	isRunning = true
	for _, op := range []string{"login", "logout"} {
		if s := meshControlRequest(t, op, f.MeshRevision()); s.Error != "unsupported" {
			t.Fatal(op, s)
		}
	}
	f.fail = C.ErrNotSupport
	if s := meshControlRequest(t, "start", f.MeshRevision()); s.Error != "unavailable" || s.Protocol != "easytier" {
		t.Fatal(s)
	}
	if f.stops != 0 {
		t.Fatal("IPC must not issue an unqualified stop after failed start", f.stops)
	}
	isRunning = false
	if s := meshControlRequest(t, "start", f.MeshRevision()); s.Error != "serviceStopped" {
		t.Fatal(s)
	}
}

func TestMeshEasyTierFrontSelection(t *testing.T) {
	old := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(old)
	for _, tc := range []struct {
		name  string
		front map[string]any
		want  string // empty means the front must be rejected
	}{
		{"manual", map[string]any{"proxies": []string{"relay"}}, "relay"},
		{"fixed-provider", map[string]any{"use": []string{"source"}, "filter": "\\Arelay\\z", "empty-fallback": "REJECT"}, "relay"},
		{"implicit-provider-direct", map[string]any{"use": []string{"source"}, "filter": "\\Arelay\\z"}, ""},
		{"empty-manual", map[string]any{"proxies": []string{"relay"}, "exclude-filter": "^relay$"}, ""},
		{"empty-manual-direct", map[string]any{"proxies": []string{"relay"}, "exclude-type": "socks5", "empty-fallback": "DIRECT"}, ""},
		{"empty-manual-reject", map[string]any{"proxies": []string{"relay"}, "exclude-filter": "^relay$", "empty-fallback": "REJECT"}, "REJECT"},
		{"empty-include-all", map[string]any{"include-all-proxies": true, "filter": "^absent$"}, ""},
		{"explicit-direct", map[string]any{"proxies": []string{"DIRECT"}, "empty-fallback": "DIRECT"}, "DIRECT"},
		{"excluded-explicit", map[string]any{"proxies": []string{"DIRECT"}, "exclude-filter": "^DIRECT$", "empty-fallback": "DIRECT"}, ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			raw := managedEasyTierConfig()
			raw["proxies"].([]any)[0].(map[string]any)["dialer-proxy"] = "front"
			front := tc.front
			front["name"], front["type"] = "front", "select"
			node := map[string]any{"name": "relay", "type": "socks5", "server": "127.0.0.1", "port": 1080}
			_, provider := front["use"]
			if provider {
				raw["proxy-providers"] = map[string]any{"source": map[string]any{"type": "inline", "payload": []any{node}}}
			} else {
				raw["proxies"] = append(raw["proxies"].([]any), node)
			}
			raw["proxy-groups"] = append(raw["proxy-groups"].([]any), front)
			data, _ := json.Marshal(raw)
			cfg, err := config.Parse(data)
			if err != nil {
				if tc.want != "" || !strings.Contains(err.Error(), "requires REJECT") {
					t.Fatal(err)
				}
				return
			}
			defer cfg.CloseMeshCandidates()
			selected := cfg.Proxies["front"].Unwrap(nil, false)
			if tc.want == "" {
				t.Fatal("empty or dynamic front allowed fallback", selected.Name())
			}
			if selected.Name() != tc.want || (provider && selected.ProxyInfo().ProviderName != "source") {
				t.Fatal("wrong front", selected.Name())
			}
		})
	}
}
