package outbound

import (
	"context"
	"errors"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	D "github.com/miekg/dns"
	"sync"
	"time"
)

// Tailscale caches server.Start and preference errors for the runtime's lifetime.
var errTailnetStartup = errors.New("tailnet startup failed")

// managedMesh owns one lazily-created runtime. The service's existing lifecycle
// opens/closes its gate; neither candidate parsing nor status opens the gate.
type managedMesh struct {
	ProxyAdapter
	mu                   sync.Mutex
	id, home             string
	revision             string
	credentialRef        string
	factory              func(string) (ProxyAdapter, error)
	createWithCredential func(path, credential string) (ProxyAdapter, error)
	requiresStart        bool
	current              ProxyAdapter
	allowed, retired     bool
	stopping             chan struct{}
	stopErr              error
	lease                *mesh.IdentityLease
	generation           uint64
}

func newManagedMesh(base ProxyAdapter, id, home string, factory func(string) (ProxyAdapter, error)) (ProxyAdapter, error) {
	// Keep the resolved app root for the lifetime of this candidate/runtime, so
	// an ancestor alias cannot change its identity between validation and start.
	home, err := mesh.ResolveHome(home)
	if err != nil {
		return nil, err
	}
	if _, err := mesh.IdentityPath(home, id); err != nil {
		return nil, err
	}
	return &managedMesh{ProxyAdapter: base, id: id, home: home, factory: factory, revision: utils.NewUUIDV4().String()}, nil
}
func (m *managedMesh) MeshID() string            { return m.id }
func (m *managedMesh) MeshRevision() string      { return m.revision }
func (m *managedMesh) MeshCredentialRef() string { return m.credentialRef }
func (m *managedMesh) runtime() (ProxyAdapter, uint64, error) {
	return m.openRuntime(nil)
}

// Passing nil means the call originated on the data plane, e.g. a health
// check. Only a control command may create an explicit-start runtime.
func (m *managedMesh) openRuntime(start context.Context) (ProxyAdapter, uint64, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if start != nil && start.Err() != nil {
		return nil, m.generation, start.Err()
	}
	if !m.allowed || m.retired {
		return nil, m.generation, errors.New("mesh service is stopped")
	}
	if m.stopping != nil || m.stopErr != nil {
		return nil, m.generation, errors.New("previous mesh runtime has not closed")
	}
	if m.current == nil {
		if m.requiresStart && start == nil {
			return nil, m.generation, errors.New("mesh runtime requires explicit start")
		}
		lease, err := mesh.AcquireIdentity(m.home, m.id)
		if err != nil {
			return nil, m.generation, err
		}
		var runtime ProxyAdapter
		if m.createWithCredential != nil {
			var credential string
			if start != nil {
				credential = mesh.Credential(start)
			}
			runtime, err = m.createWithCredential(lease.Path, credential)
		} else {
			runtime, err = m.factory(lease.Path)
		}
		if err != nil {
			lease.Close()
			return nil, m.generation, err
		}
		m.current, m.lease = runtime, lease
		m.generation++
	}
	return m.current, m.generation, nil
}
func (m *managedMesh) SetMeshRunning(ctx context.Context, enabled bool) error {
	return m.setMeshRunning(ctx, enabled, 0)
}

func (m *managedMesh) setMeshRunning(ctx context.Context, enabled bool, expected uint64) error {
	m.mu.Lock()
	if expected != 0 && expected != m.generation {
		m.mu.Unlock()
		return context.Canceled
	}
	if enabled {
		defer m.mu.Unlock()
		if m.retired || m.stopping != nil || m.stopErr != nil {
			return errors.New("mesh runtime cannot restart yet")
		}
		m.allowed = true
		return nil
	}
	m.allowed = false
	if m.current != nil && m.stopping == nil {
		done, runtime, lease := make(chan struct{}), m.current, m.lease
		m.stopping = done
		m.generation++
		if c, ok := runtime.(interface{ Cancel() }); ok {
			c.Cancel()
		}
		go func() {
			err := runtime.Close()
			if err == nil {
				err = lease.Close()
			}
			m.mu.Lock()
			m.stopErr = err
			if err == nil {
				m.current, m.lease = nil, nil
			}
			m.stopping = nil
			close(done)
			m.mu.Unlock()
		}()
	}
	done := m.stopping
	err := m.stopErr
	m.mu.Unlock()
	if done != nil {
		select {
		case <-done:
			m.mu.Lock()
			err = m.stopErr
			m.mu.Unlock()
		case <-ctx.Done():
			return ctx.Err()
		}
	}
	return err
}
func (m *managedMesh) Close() error {
	m.mu.Lock()
	m.retired = true
	m.mu.Unlock()
	ctx, cancel := context.WithTimeout(context.Background(), 8*time.Second)
	defer cancel()
	return errors.Join(m.SetMeshRunning(ctx, false), m.ProxyAdapter.Close())
}
func (m *managedMesh) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	if (m.Type() == C.EasyTier || m.Type() == C.ZeroTier) && op != "start" && op != "status" {
		return mesh.Status{}, C.ErrNotSupport
	}
	m.mu.Lock()
	current, gen := m.current, m.generation
	if m.stopping != nil || m.retired || !m.allowed {
		current = nil
	}
	m.mu.Unlock()
	if op == "start" || op == "login" {
		var err error
		current, gen, err = m.openRuntime(ctx)
		if err != nil {
			return mesh.Status{}, err
		}
	}
	state := mesh.Status{ID: m.id, Generation: gen, State: "disconnected"}
	if current == nil {
		if op != "status" {
			return state, errors.New("mesh runtime has not started")
		}
		return state, nil
	}
	control, ok := current.(mesh.Control)
	if !ok {
		return state, C.ErrNotSupport
	}
	state, err := control.MeshCommand(ctx, op)
	// Only this runtime owns the lease. A late IPC completion can belong to
	// a previous generation even when the proxy and revision are unchanged.
	closeTailnet := m.Type() == C.Tailscale && (op == "logout" ||
		((op == "start" || op == "login") && (ctx.Err() != nil || errors.Is(err, context.DeadlineExceeded) || errors.Is(err, errTailnetStartup))))
	failedStart := op == "start" && (m.Type() == C.EasyTier || m.Type() == C.ZeroTier) && !state.RuntimeReady && (err != nil || ctx.Err() != nil)
	if closeTailnet || failedStart {
		stopCtx, cancel := context.WithTimeout(context.Background(), 8*time.Second)
		defer cancel()
		if err = errors.Join(err, ctx.Err(), m.setMeshRunning(stopCtx, false, gen)); err != nil {
			return mesh.Status{}, err
		}
		state.ID, state.Generation = m.id, gen
		return state, nil
	}
	m.mu.Lock()
	defer m.mu.Unlock()
	if gen != m.generation || current != m.current || m.stopping != nil {
		return mesh.Status{}, context.Canceled
	}
	state.ID, state.Generation = m.id, gen
	return state, err
}
func (m *managedMesh) DialContext(ctx context.Context, md *C.Metadata) (C.Conn, error) {
	runtime, _, err := m.runtime()
	if err != nil {
		return nil, err
	}
	return runtime.DialContext(ctx, md)
}
func (m *managedMesh) ListenPacketContext(ctx context.Context, md *C.Metadata) (C.PacketConn, error) {
	runtime, _, err := m.runtime()
	if err != nil {
		return nil, err
	}
	return runtime.ListenPacketContext(ctx, md)
}
func (m *managedMesh) ExchangeDNS(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
	if m.Type() == C.EasyTier || m.Type() == C.ZeroTier {
		return nil, C.ErrNotSupport
	}
	runtime, _, err := m.runtime()
	if err != nil {
		return nil, err
	}
	return exchangeProxyDNS(ctx, runtime, msg)
}

func (m *managedMesh) ResolveUDP(ctx context.Context, md *C.Metadata) error {
	runtime, _, err := m.runtime()
	if err != nil {
		return err
	}
	return runtime.ResolveUDP(ctx, md)
}

func meshID(p ProxyAdapter) string {
	if m, ok := p.(mesh.Managed); ok {
		return m.MeshID()
	}
	return ""
}
func meshRunning(ctx context.Context, p ProxyAdapter, running bool) error {
	if m, ok := p.(mesh.Managed); ok {
		return m.SetMeshRunning(ctx, running)
	}
	return nil
}
func meshCommand(ctx context.Context, p ProxyAdapter, op string) (mesh.Status, error) {
	if m, ok := p.(mesh.Control); ok {
		return m.MeshCommand(ctx, op)
	}
	return mesh.Status{}, C.ErrNotSupport
}
func (p *autoCloseProxyAdapter) MeshID() string { return meshID(p.ProxyAdapter) }
func meshCredentialRef(p ProxyAdapter) string {
	if node, ok := p.(interface{ MeshCredentialRef() string }); ok {
		return node.MeshCredentialRef()
	}
	return ""
}
func (p *autoCloseProxyAdapter) MeshCredentialRef() string { return meshCredentialRef(p.ProxyAdapter) }
func (p *SingMux) MeshCredentialRef() string               { return meshCredentialRef(p.ProxyAdapter) }
func meshRevision(p ProxyAdapter) string {
	if m, ok := p.(mesh.Managed); ok {
		return m.MeshRevision()
	}
	return ""
}
func (p *autoCloseProxyAdapter) MeshRevision() string { return meshRevision(p.ProxyAdapter) }
func (p *SingMux) MeshRevision() string               { return meshRevision(p.ProxyAdapter) }
func (p *autoCloseProxyAdapter) SetMeshRunning(ctx context.Context, v bool) error {
	return meshRunning(ctx, p.ProxyAdapter, v)
}
func (p *autoCloseProxyAdapter) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	return meshCommand(ctx, p.ProxyAdapter, op)
}
func (p *SingMux) MeshID() string { return meshID(p.ProxyAdapter) }
func (p *SingMux) SetMeshRunning(ctx context.Context, v bool) error {
	return meshRunning(ctx, p.ProxyAdapter, v)
}
func (p *SingMux) MeshCommand(ctx context.Context, op string) (mesh.Status, error) {
	return meshCommand(ctx, p.ProxyAdapter, op)
}
