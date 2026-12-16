//go:build with_gvisor && !no_tailscale && !no_easytier

package main

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/component/mesh"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/tunnel"
)

const controlFixtureID = "2a885cae-0f02-46c2-a338-f910dc135397"

type controlFixture struct {
	*outbound.Base
	mu              sync.Mutex
	stops           int
	entered, finish chan struct{}
	fail            error
}

func newControlFixture() *controlFixture {
	return &controlFixture{Base: outbound.NewBase(outbound.BaseOption{Name: "mesh:" + controlFixtureID, Type: C.Tailscale})}
}
func (f *controlFixture) MeshID() string       { return controlFixtureID }
func (f *controlFixture) MeshRevision() string { return "fixture-revision" }
func (f *controlFixture) SetMeshRunning(_ context.Context, running bool) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	if !running {
		f.stops++
	}
	return nil
}
func (f *controlFixture) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	if f.fail != nil {
		return mesh.Status{}, f.fail
	}
	if op == "login" && f.entered != nil {
		close(f.entered)
		select {
		case <-f.finish:
		case <-ctx.Done():
			return mesh.Status{}, ctx.Err()
		}
		return mesh.Status{State: "needsLogin", LoginURL: "https://fixture.invalid/login"}, nil
	}
	return mesh.Status{State: "disconnected"}, nil
}

func TestMeshReadOnlyTimeoutDoesNotStopRuntime(t *testing.T) {
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	f := newControlFixture()
	f.fail = context.DeadlineExceeded
	tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(f)}, nil)
	if s := meshControlRequest(t, "status", ""); s.Error != "timeout" {
		t.Fatal(s)
	}
	if f.stops != 0 {
		t.Fatal("read-only timeout stopped runtime")
	}
}

type lateTailnetCommand struct {
	*controlFixture
	pending string
}

func (f *lateTailnetCommand) MeshCommand(_ context.Context, op string) (mesh.Status, error) {
	if op == f.pending {
		close(f.entered)
		<-f.finish
		if op == "logout" {
			return mesh.Status{}, context.Canceled
		}
		return mesh.Status{}, context.DeadlineExceeded
	}
	return mesh.Status{State: "connected"}, nil
}

func TestMeshLateTailnetCommandDoesNotStopReplacement(t *testing.T) {
	oldProxies, oldProviders, oldRunning := tunnel.Proxies(), tunnel.Providers(), isRunning
	defer func() { tunnel.UpdateProxies(oldProxies, oldProviders); isRunning = oldRunning }()
	isRunning = true
	for _, op := range []string{"login", "logout"} {
		t.Run(op, func(t *testing.T) {
			f := &lateTailnetCommand{controlFixture: newControlFixture(), pending: op}
			f.entered, f.finish = make(chan struct{}), make(chan struct{})
			tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(f)}, nil)
			done := make(chan mesh.Status, 1)
			go func() { done <- meshControlRequest(t, op, f.MeshRevision()) }()
			<-f.entered
			stop := meshControlRequest(t, "cancel", f.MeshRevision())
			start := meshControlRequest(t, "start", f.MeshRevision())
			close(f.finish)
			if s := <-done; stop.Error != "" || start.State != "connected" || s.Error == "" || f.stops != 1 {
				t.Fatalf("late %s interrupted replacement: stops=%d error=%s", op, f.stops, s.Error)
			}
		})
	}
}

func meshControlRequest(t *testing.T, op, revision string) mesh.Status {
	t.Helper()
	b, _ := json.Marshal(meshRequest{Op: op, ID: controlFixtureID, Revision: revision})
	var s mesh.Status
	if err := json.Unmarshal([]byte(handleMeshControl(string(b))), &s); err != nil {
		t.Fatal(err)
	}
	return s
}

func TestMeshControlOfflineContentionAndStaleResponse(t *testing.T) {
	oldProxies, oldProviders, oldRunning := tunnel.Proxies(), tunnel.Providers(), isRunning
	defer func() { tunnel.UpdateProxies(oldProxies, oldProviders); isRunning = oldRunning }()
	f := newControlFixture()
	tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(f)}, nil)
	isRunning = false
	if s := meshControlRequest(t, "status", ""); s.Error != "" || s.State != "disconnected" {
		t.Fatal(s)
	}
	if s := meshControlRequest(t, "start", f.MeshRevision()); s.Error != "serviceStopped" {
		t.Fatal(s)
	}
	runLock.Lock()
	busy := meshControlRequest(t, "status", "")
	runLock.Unlock()
	if busy.Error != "busy" {
		t.Fatal(busy)
	}
	isRunning = true
	if s := meshControlRequest(t, "login", "old"); s.Error != "stale" {
		t.Fatal(s)
	}
	f.entered, f.finish = make(chan struct{}), make(chan struct{})
	done := make(chan mesh.Status, 1)
	go func() { done <- meshControlRequest(t, "login", f.MeshRevision()) }()
	<-f.entered
	replacement := newControlFixture()
	runLock.Lock()
	tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): adapter.NewProxy(replacement)}, nil)
	runLock.Unlock()
	close(f.finish)
	if s := <-done; s.Error != "stale" || s.LoginURL != "" {
		t.Fatal(s)
	}
}

func TestForgetCarrierRequiresUnboundIdentityAndNoActiveLease(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)

	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	const id = "123e4567-e89b-42d3-a456-426614174000"

	lease, err := mesh.AcquireIdentity(C.Path.HomeDir(), id)
	if err != nil {
		t.Fatal(err)
	}
	if err := lease.Close(); err != nil {
		t.Fatal(err)
	}

	node, err := adapter.ParseProxy(map[string]any{
		"name": "Aether fixture", "type": "aether-wg", "fluxora-id": id,
	})
	if err != nil {
		t.Fatal(err)
	}
	tunnel.UpdateProxies(map[string]C.Proxy{"Aether fixture": node}, nil)
	bound, _ := json.Marshal(meshRequest{Op: "forgetCarrier", ID: id})
	var status mesh.Status
	if err := json.Unmarshal([]byte(handleMeshControl(string(bound))), &status); err != nil {
		t.Fatal(err)
	}
	if status.Error != "inUse" {
		t.Fatalf("bound identity removal was not rejected: %+v", status)
	}
	if _, err := os.Stat(lease.Path); err != nil {
		t.Fatal("bound identity was removed", err)
	}

	tunnel.UpdateProxies(nil, nil)
	active, err := mesh.AcquireIdentity(C.Path.HomeDir(), id)
	if err != nil {
		t.Fatal(err)
	}
	status = mesh.Status{}
	if err := json.Unmarshal([]byte(handleMeshControl(string(bound))), &status); err != nil {
		t.Fatal(err)
	}
	if status.Error != "unavailable" {
		t.Fatalf("active identity lease was not respected: %+v", status)
	}
	if _, err := os.Stat(active.Path); err != nil {
		t.Fatal("active identity was removed", err)
	}
	if err := active.Close(); err != nil {
		t.Fatal(err)
	}

	status = mesh.Status{}
	if err := json.Unmarshal([]byte(handleMeshControl(string(bound))), &status); err != nil {
		t.Fatal(err)
	}
	if status.Error != "" || status.ID != id {
		t.Fatalf("unbound inactive identity was not removed: %+v", status)
	}
	if _, err := os.Stat(active.Path); !os.IsNotExist(err) {
		t.Fatalf("identity still exists after removal: %v", err)
	}
}

func TestMeshRejectedControllerDoesNotStopLiveIdentity(t *testing.T) {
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
	f := newControlFixture()
	currentConfig.Proxies[f.Name()] = adapter.NewProxy(f)
	var bad map[string]any
	_ = json.Unmarshal(raw, &bad)
	bad["external-controller"] = "not-an-address"
	data, _ := json.Marshal(bad)
	_ = os.WriteFile(path, data, 0600)
	if err := setupConfig(defaultSetupParams()); err == nil {
		t.Fatal("invalid controller accepted")
	}
	if f.stops != 0 {
		t.Fatal("rejected candidate stopped live identity", f.stops)
	}
}

func TestMeshUnchangedConfigKeepsLiveInstance(t *testing.T) {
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
	f := newControlFixture()
	currentConfig.Proxies[f.Name()] = adapter.NewProxy(f)
	accepted := currentConfig
	for i := 0; i < 3; i++ {
		if err := setupConfig(defaultSetupParams()); err != nil {
			t.Fatal(err)
		}
		if currentConfig != accepted || tunnel.LookupProxy(f.Name()).Adapter() != f || f.stops != 0 {
			t.Fatal("unchanged config rebuilt or stopped the live instance")
		}
	}
	if _, err := os.Stat(filepath.Join(C.Path.HomeDir(), "mesh")); !os.IsNotExist(err) {
		t.Fatal("config reuse created an identity without an explicit start")
	}
}

func TestMeshExternalReloadRequiresLifecycleOwner(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	for _, owned := range []string{"live", "candidate"} {
		t.Run(owned, func(t *testing.T) {
			f := newControlFixture()
			live := adapter.NewProxy(f)
			tunnel.UpdateProxies(map[string]C.Proxy{}, nil)
			candidate, err := config.Parse(meshDNSConfig(t, "tailscale", false))
			if err != nil {
				t.Fatal(err)
			}
			defer candidate.CloseMeshCandidates()
			if owned == "live" {
				tunnel.UpdateProxies(map[string]C.Proxy{f.Name(): live}, nil)
			} else {
				candidate.Proxies[f.Name()] = live
			}
			// A controller error must not mask lifecycle rejection or change live state.
			candidate.Controller.ExternalController = "not-an-address"
			for name, apply := range map[string]func() error{
				"hub":             func() error { return hub.ApplyConfig(candidate) },
				"http-controller": func() error { return executor.ApplyConfig(candidate, true) },
			} {
				if err := apply(); err == nil || !strings.Contains(err.Error(), "Fluxora lifecycle transaction") {
					t.Fatalf("%s bypassed the mesh lifecycle owner: %v", name, err)
				}
				if (owned == "live" && tunnel.LookupProxy(f.Name()) != live) ||
					(owned == "candidate" && tunnel.LookupProxy(f.Name()) != nil) || f.stops != 0 {
					t.Fatal("rejected external config displaced the live instance")
				}
			}
		})
	}
}

func TestMeshExternalReloadPreservesOrdinaryConfiguration(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	tunnel.UpdateProxies(map[string]C.Proxy{}, nil)
	candidate, err := config.Parse(meshDNSConfig(t, "tailscale", false))
	if err != nil {
		t.Fatal(err)
	}
	defer candidate.CloseMeshCandidates()
	for _, apply := range []func() error{
		func() error { return hub.ApplyConfig(candidate) },
		func() error { return executor.ApplyConfig(candidate, true) },
	} {
		if err := apply(); err != nil {
			t.Fatal("ordinary external reload rejected", err)
		}
		if tunnel.LookupProxy("home") != candidate.Proxies["home"] {
			t.Fatal("ordinary candidate not published")
		}
	}
}

func TestMeshExternalReloadSerializedWithOwner(t *testing.T) {
	oldHome := C.Path.HomeDir()
	C.SetHomeDir(t.TempDir())
	defer C.SetHomeDir(oldHome)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	tunnel.UpdateProxies(map[string]C.Proxy{}, nil)
	owner, err := config.Parse(meshDNSConfig(t, "tailscale", false))
	if err != nil {
		t.Fatal(err)
	}
	defer owner.CloseMeshCandidates()
	external, err := config.Parse(meshDNSConfig(t, "tailscale", false))
	if err != nil {
		t.Fatal(err)
	}
	defer external.CloseMeshCandidates()
	f := newControlFixture()
	owner.Proxies[f.Name()] = adapter.NewProxy(f)
	entered, release := make(chan struct{}), make(chan struct{})
	ownerDone, externalDone := make(chan error, 1), make(chan error, 1)
	go func() {
		ownerDone <- executor.ApplyConfigWithController(owner, nil, true, func() error { return nil }, func(*config.Config) error {
			close(entered)
			<-release
			return nil
		})
	}()
	<-entered
	go func() { externalDone <- executor.ApplyConfig(external, true) }()
	close(release)
	if err := <-ownerDone; err != nil {
		t.Fatal(err)
	}
	if err := <-externalDone; err == nil || !strings.Contains(err.Error(), "Fluxora lifecycle transaction") {
		t.Fatal("queued reload displaced the newly committed mesh owner", err)
	}
	if tunnel.LookupProxy(f.Name()) != owner.Proxies[f.Name()] || f.stops != 0 {
		t.Fatal("external reload changed mesh ownership")
	}
}
