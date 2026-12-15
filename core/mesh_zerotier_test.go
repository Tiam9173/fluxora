//go:build with_gvisor && !no_tailscale && !no_easytier && !no_zerotier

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
	"github.com/metacubex/mihomo/tunnel"
)

const ztControlRef = "b5a93831-f5d9-4436-a65d-cc3657035e94"

func meshZeroTierConfig() map[string]any {
	name := "mesh:" + controlFixtureID
	return map[string]any{
		"proxies":      []any{map[string]any{"name": name, "type": "zerotier", "mesh-id": controlFixtureID, "mesh-credential-ref": ztControlRef, "network": "0123456789abcdef", "udp": true}},
		"proxy-groups": []any{map[string]any{"name": "one", "type": "select", "proxies": []string{name}}, map[string]any{"name": "two", "type": "select", "proxies": []string{name}}},
		"dns":          map[string]any{"enable": false}, "profile": map[string]any{"store-selected": false, "store-fake-ip": false}, "rules": []string{"MATCH,REJECT"},
	}
}

func TestMeshZeroTierConfigLifecycle(t *testing.T) {
	prepareConfigUpdateTest(t)
	home := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(home)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	currentConfig, currentRawConfig = nil, nil
	path := filepath.Join(C.Path.HomeDir(), C.Path.Config())
	setup := func(raw map[string]any) error {
		t.Helper()
		data, err := json.Marshal(raw)
		if err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, data, 0600); err != nil {
			t.Fatal(err)
		}
		return setupConfig(defaultSetupParams())
	}
	if err := setup(meshZeroTierConfig()); err != nil {
		t.Fatal(err)
	}
	live := currentConfig
	defer live.CloseMeshCandidates()
	name := "mesh:" + controlFixtureID
	managed := live.Proxies[name].Adapter().(mesh.Managed)
	if managed.MeshID() != controlFixtureID || managed.(interface{ MeshCredentialRef() string }).MeshCredentialRef() != ztControlRef {
		t.Fatal("managed identity not forwarded")
	}
	if err := setup(meshZeroTierConfig()); err != nil || currentConfig != live {
		t.Fatal("unchanged configuration rebuilt", err)
	}
	for _, group := range []string{"one", "two"} {
		if live.Proxies[group].Unwrap(nil, false) != live.Proxies[name] {
			t.Fatal("group did not share runtime")
		}
	}
	for _, change := range []map[string]any{
		{"network": "ff00000000000000"}, {"network": 1234567890123456}, {"dialer-proxy": "one"}, {"dialer-proxy": "missing"},
		{"identity-secret": "synthetic-invalid"}, {"smux": map[string]any{"enabled": true}}, {"mesh-credential-ref": "invalid"},
	} {
		raw := meshZeroTierConfig()
		for k, v := range change {
			raw["proxies"].([]any)[0].(map[string]any)[k] = v
		}
		if err := setup(raw); err == nil {
			t.Fatal("invalid candidate applied")
		}
		if currentConfig != live || tunnel.LookupProxy(name) != live.Proxies[name] {
			t.Fatal("rejected candidate displaced live instance")
		}
	}
	if status := meshControlRequest(t, "status", ""); status.Protocol != "zerotier" || status.State != "disconnected" || status.Error != "" {
		t.Fatal(status)
	}
	if _, err := os.Stat(filepath.Join(C.Path.HomeDir(), "mesh")); !os.IsNotExist(err) {
		t.Fatal("validation or status created identity")
	}
	for _, fallback := range []string{"DIRECT", "REJECT"} {
		raw := meshZeroTierConfig()
		raw["proxies"].([]any)[0].(map[string]any)["dialer-proxy"] = "front"
		raw["proxy-providers"] = map[string]any{"private": map[string]any{"type": "inline", "payload": []any{map[string]any{"name": "relay", "type": "socks5", "server": "127.0.0.1", "port": 1080, "udp": true}}}}
		raw["proxy-groups"] = append(raw["proxy-groups"].([]any), map[string]any{"name": "front", "type": "select", "use": []string{"private"}, "filter": "^relay$", "empty-fallback": fallback})
		data, _ := json.Marshal(raw)
		cfg, err := config.Parse(data)
		if fallback == "DIRECT" {
			if err == nil || !strings.Contains(err.Error(), "requires REJECT") {
				t.Fatal("dynamic provider may fall back to DIRECT", err)
			}
			continue
		}
		if err != nil {
			t.Fatal(err)
		}
		defer cfg.CloseMeshCandidates()
		if got := cfg.Proxies["front"].Unwrap(nil, false); got.Name() != "relay" || got.ProxyInfo().ProviderName != "private" {
			t.Fatal("provider selection was ambiguous")
		}
	}
}

type ztControlFixture struct {
	*controlFixture
	received int
}

func (f *ztControlFixture) MeshCredentialRef() string { return ztControlRef }
func (f *ztControlFixture) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	if mesh.Credential(ctx) == "synthetic-only" && op == "start" {
		f.received++
	}
	return mesh.Status{State: "needsApproval", RuntimeReady: true}, nil
}

func TestMeshZeroTierControlCredentialBinding(t *testing.T) {
	oldProxies, oldProviders, oldRunning := tunnel.Proxies(), tunnel.Providers(), isRunning
	defer func() { tunnel.UpdateProxies(oldProxies, oldProviders); isRunning = oldRunning }()
	f := &ztControlFixture{controlFixture: newControlFixture()}
	f.Base = outbound.NewBase(outbound.BaseOption{Name: "mesh:" + controlFixtureID, Type: C.ZeroTier})
	tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(f)}, nil)
	if zeroTierFrontReady("missing") {
		t.Fatal("missing front accepted")
	}
	for _, front := range []C.ProxyAdapter{
		outbound.NewReject(), outbound.NewRejectDrop(), outbound.NewBase(outbound.BaseOption{Name: "no-udp", Type: C.Socks5}),
	} {
		tunnel.UpdateProxies(map[string]C.Proxy{front.Name(): adapter.NewProxy(front)}, nil)
		if zeroTierFrontReady(front.Name()) {
			t.Fatal("unusable UDP front accepted")
		}
	}
	tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(f)}, nil)
	isRunning = true
	var capabilities mesh.Status
	if json.Unmarshal([]byte(handleMeshControl(`{"op":"capabilities"}`)), &capabilities) != nil || !slices.Contains(capabilities.Protocols, "zerotier") {
		t.Fatal("missing protocol capability")
	}
	send := func(op, protocol, ref, revision string) mesh.Status {
		t.Helper()
		data, _ := json.Marshal(meshRequest{Op: op, ID: controlFixtureID, Revision: revision, Protocol: protocol, CredentialRef: ref, Credential: "synthetic-only"})
		response := handleMeshControl(string(data))
		var status mesh.Status
		if strings.Contains(response, "synthetic-only") || strings.Contains(response, ztControlRef) || json.Unmarshal([]byte(response), &status) != nil {
			t.Fatal("credential material in response or malformed status")
		}
		return status
	}
	for _, test := range []struct{ op, protocol, ref, revision string }{
		{"start", "tailscale", ztControlRef, f.MeshRevision()}, {"start", "zerotier", controlFixtureID, f.MeshRevision()},
		{"start", "", ztControlRef, f.MeshRevision()}, {"start", "zerotier", "", f.MeshRevision()},
		{"start", "zerotier", ztControlRef, "old"}, {"status", "zerotier", ztControlRef, f.MeshRevision()},
		{"login", "zerotier", ztControlRef, f.MeshRevision()},
	} {
		if s := send(test.op, test.protocol, test.ref, test.revision); s.Error == "" || f.received != 0 {
			t.Fatal("wrong owner accepted credentials")
		}
	}
	if s := send("start", "zerotier", ztControlRef, f.MeshRevision()); s.Error != "" || s.Protocol != "zerotier" || s.State != "needsApproval" || f.received != 1 {
		t.Fatal("valid owner not reached")
	}
	if s := meshControlRequest(t, "cancel", f.MeshRevision()); s.State != "disconnected" || s.Error != "" || f.stops != 1 {
		t.Fatal("leave failed")
	}
}
