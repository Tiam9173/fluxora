package outbound

import (
	"context"
	"errors"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	"os"
	"path/filepath"
	"runtime"
	"sync/atomic"
	"testing"
	"time"
)

type meshRuntimeFixture struct {
	*Base
	cancelled chan struct{}
	drain     chan struct{}
	result    chan struct{}
	entered   chan struct{}
}

func TestManagedMeshPinsSystemAliasBeforeStart(t *testing.T) {
	root := t.TempDir()
	physical := filepath.Join(root, "user")
	if err := os.MkdirAll(filepath.Join(physical, "app"), 0700); err != nil {
		t.Fatal(err)
	}
	alias := filepath.Join(root, "data")
	if err := os.Symlink(physical, alias); err != nil {
		t.Fatal(err)
	}
	base := NewBase(BaseOption{Name: "mesh-alias", Type: C.Tailscale})
	var closed atomic.Int32
	var startedPath string
	p, err := newManagedMesh(base, "2a885cae-0f02-46c2-a338-f910dc135397", filepath.Join(alias, "app"), func(path string) (ProxyAdapter, error) {
		startedPath = path
		return &meshResourceFixture{Base: base, closed: &closed}, nil
	})
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	defer m.Close()
	expected, err := mesh.IdentityPath(filepath.Join(physical, "app"), m.MeshID())
	if err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(expected); !os.IsNotExist(err) {
		t.Fatal("candidate created identity", err)
	}
	other := t.TempDir()
	if err := os.MkdirAll(filepath.Join(other, "app"), 0700); err != nil {
		t.Fatal(err)
	}
	if err := os.Remove(alias); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink(other, alias); err != nil {
		t.Fatal(err)
	}
	if err := m.SetMeshRunning(context.Background(), true); err != nil {
		t.Fatal(err)
	}
	if _, err := m.MeshCommand(context.Background(), "start"); err != nil {
		t.Fatal(err)
	}
	if startedPath != expected {
		t.Fatal("ancestor alias changed runtime identity", startedPath)
	}
	if _, err := os.Stat(filepath.Join(other, "app", "mesh")); !os.IsNotExist(err) {
		t.Fatal("runtime wrote to replacement root", err)
	}
}

func TestManagedMeshRepeatedCyclesReclaimRuntime(t *testing.T) {
	base := NewBase(BaseOption{Name: "mesh-resource", Type: C.Tailscale})
	var opened, closed atomic.Int32
	before := runtime.NumGoroutine()
	home, err := filepath.EvalSymlinks(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	p, err := newManagedMesh(base, "2a885cae-0f02-46c2-a338-f910dc135397", home, func(string) (ProxyAdapter, error) {
		opened.Add(1)
		return &meshResourceFixture{Base: base, closed: &closed}, nil
	})
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	started := time.Now()
	for i := 0; i < 100; i++ {
		if err := m.SetMeshRunning(context.Background(), true); err != nil {
			t.Fatal(err)
		}
		if _, err := m.MeshCommand(context.Background(), "start"); err != nil {
			t.Fatal(err)
		}
		if err := m.SetMeshRunning(context.Background(), false); err != nil {
			t.Fatal(err)
		}
	}
	if err := m.Close(); err != nil {
		t.Fatal(err)
	}
	runtime.GC()
	after := runtime.NumGoroutine()
	if opened.Load() != 100 || closed.Load() != 100 {
		t.Fatal(opened.Load(), closed.Load())
	}
	if after > before+2 {
		t.Fatalf("goroutines before=%d after=%d", before, after)
	}
	t.Logf("FAKE runtime cycles=100 elapsed=%s opened=%d closed=%d goroutines_before=%d after=%d", time.Since(started), opened.Load(), closed.Load(), before, after)
}

type meshResourceFixture struct {
	*Base
	closed *atomic.Int32
}

type tailnetExpiryFixture struct {
	*meshResourceFixture
}

func (f *tailnetExpiryFixture) MeshCommand(_ context.Context, op string) (mesh.Status, error) {
	switch op {
	case "status", "login":
		return mesh.Status{}, context.DeadlineExceeded
	case "logout":
		return mesh.Status{State: "needsLogin"}, nil
	}
	return mesh.Status{State: "connected"}, nil
}

func TestManagedMeshTailnetClosesOnlyMutatingCommands(t *testing.T) {
	ctx := context.Background()
	base := NewBase(BaseOption{Name: "mesh-test", Type: C.Tailscale})
	var closed atomic.Int32
	p, err := newManagedMesh(base, "2a885cae-0f02-46c2-a338-f910dc135397", t.TempDir(), func(string) (ProxyAdapter, error) {
		return &tailnetExpiryFixture{&meshResourceFixture{Base: base, closed: &closed}}, nil
	})
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	defer m.Close()
	for i, op := range []string{"login", "logout"} {
		if err := m.SetMeshRunning(ctx, true); err != nil {
			t.Fatal(err)
		}
		if _, err := m.MeshCommand(ctx, "start"); err != nil {
			t.Fatal(err)
		}
		if _, err := m.MeshCommand(ctx, "status"); !errors.Is(err, context.DeadlineExceeded) || closed.Load() != int32(i) {
			t.Fatal("read-only timeout closed runtime", err)
		}
		s, err := m.MeshCommand(ctx, op)
		if op == "login" && !errors.Is(err, context.DeadlineExceeded) || op == "logout" && (err != nil || s.State != "needsLogin") {
			t.Fatal("unexpected command result", op, err)
		}
		if closed.Load() != int32(i+1) || m.current != nil || m.allowed {
			t.Fatal("runtime or lease still active after", op)
		}
	}
}

func (f *meshResourceFixture) Close() error { f.closed.Add(1); return nil }
func (f *meshResourceFixture) MeshCommand(context.Context, string) (mesh.Status, error) {
	return mesh.Status{State: "connected"}, nil
}

func (f *meshRuntimeFixture) Cancel() {
	select {
	case <-f.cancelled:
	default:
		close(f.cancelled)
	}
}
func (f *meshRuntimeFixture) Close() error { f.Cancel(); <-f.drain; return nil }
func (f *meshRuntimeFixture) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	if op == "login" {
		close(f.entered)
		select {
		case <-f.result:
		case <-ctx.Done():
			return mesh.Status{}, ctx.Err()
		}
	}
	return mesh.Status{State: "connected", LoginURL: "https://fixture.invalid/login"}, nil
}
func TestManagedMeshLifecycle(t *testing.T) {
	base := NewBase(BaseOption{Name: "mesh-test", Type: C.Tailscale})
	var created atomic.Int32
	var current *meshRuntimeFixture
	home, err := filepath.EvalSymlinks(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	factory := func(string) (ProxyAdapter, error) {
		created.Add(1)
		current = &meshRuntimeFixture{Base: base, cancelled: make(chan struct{}), drain: make(chan struct{}), result: make(chan struct{}), entered: make(chan struct{})}
		return current, nil
	}
	p, err := newManagedMesh(base, "2a885cae-0f02-46c2-a338-f910dc135397", home, factory)
	if err != nil {
		t.Fatal(err)
	}
	m := p.(*managedMesh)
	if s, e := m.MeshCommand(context.Background(), "status"); e != nil || s.State != "disconnected" || created.Load() != 0 {
		t.Fatal(s, e)
	}
	if _, e := m.MeshCommand(context.Background(), "start"); e == nil {
		t.Fatal("candidate activated")
	}
	if e := m.SetMeshRunning(context.Background(), true); e != nil {
		t.Fatal(e)
	}
	if _, e := m.MeshCommand(context.Background(), "start"); e != nil {
		t.Fatal(e)
	}
	result := make(chan error, 1)
	go func() { _, e := m.MeshCommand(context.Background(), "login"); result <- e }()
	<-current.entered
	// Ensure the pending response belongs to the old instance before stop.
	old := current
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Millisecond)
	defer cancel()
	if e := m.SetMeshRunning(ctx, false); !errors.Is(e, context.DeadlineExceeded) {
		t.Fatal(e)
	}
	if e := m.SetMeshRunning(context.Background(), true); e == nil {
		t.Fatal("restarted before drain")
	}
	close(old.result)
	if e := <-result; e == nil {
		t.Fatal("old login result published")
	}
	close(old.drain)
	if e := m.SetMeshRunning(context.Background(), false); e != nil {
		t.Fatal(e)
	}
	if e := m.SetMeshRunning(context.Background(), true); e != nil {
		t.Fatal(e)
	}
	if _, e := m.MeshCommand(context.Background(), "start"); e != nil {
		t.Fatal(e)
	}
	if created.Load() != 2 {
		t.Fatal(created.Load())
	}
	close(current.drain)
	if e := m.Close(); e != nil {
		t.Fatal(e)
	}
	if e := m.SetMeshRunning(context.Background(), true); e == nil {
		t.Fatal("retired runtime restarted")
	}
}
