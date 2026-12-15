//go:build with_mesh_easytier && !no_easytier

package outbound

import (
	"context"
	"errors"
	"math/rand/v2"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"

	"github.com/easytier/easytier/easytier-go/platform"
	"github.com/metacubex/mihomo/component/easytier"
	C "github.com/metacubex/mihomo/constant"
)

// The guest still asks for STUN and DNS with disable_p2p. Supply all three
// capabilities: leaving any nil installs the dependency's native defaults.
type fixedPeer struct {
	sockets  easytier.SocketFactory
	endpoint netip.AddrPort
	mu       sync.Mutex
	ports    map[uint16]struct{}
}

var errNotPeer = errors.New("operation outside managed EasyTier peer")

// A peer can retain the previous TCP tuple across a local WASM restart.
// Vary the first port across processes and advance it across runtime generations.
var easyTierSourcePortCursor = rand.Uint32()

const easyTierFirstPort = 49152

func peerServices(d C.Dialer, endpoint netip.AddrPort) platform.Services {
	p := &fixedPeer{sockets: easytier.SocketFactory{Dialer: d}, endpoint: endpoint}
	return platform.Services{Sockets: p, DNS: p, Environment: p}
}

func (p *fixedPeer) ConnectTCP(ctx context.Context, o platform.TCPConnectOptions) (net.Conn, error) {
	if o.RemoteAddr == nil || (o.Purpose != platform.TCPConnectManual && o.Purpose != platform.TCPConnectDirect) ||
		o.RemoteAddr.Port != int(p.endpoint.Port()) || o.RemoteAddr.AddrPort().Addr().Unmap() != p.endpoint.Addr() {
		return nil, errNotPeer
	}
	return p.sockets.ConnectTCP(ctx, o)
}
func (*fixedPeer) BindUDP(context.Context, platform.UDPBindOptions) (net.PacketConn, error) {
	return nil, errNotPeer
}

// The WASM TCP stack leases a source port for outgoing streams through
// ListenTCP. The lease belongs to that stack only. Never bind a host socket.
func (p *fixedPeer) ListenTCP(ctx context.Context, o platform.TCPListenOptions) (net.Listener, error) {
	addr := o.Bind.LocalAddr
	if o.Purpose != platform.TCPListenPortLease || addr == nil || addr.Port != 0 || !addr.IP.IsUnspecified() {
		return nil, errNotPeer
	}
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	p.mu.Lock()
	defer p.mu.Unlock()
	start := easyTierFirstPort + atomic.AddUint32(&easyTierSourcePortCursor, 1)%(65536-easyTierFirstPort)
	return p.leasePort(uint16(start))
}

// Caller holds p.mu. Only the guest that issued a lease may release it.
func (p *fixedPeer) leasePort(port uint16) (net.Listener, error) {
	if p.ports == nil {
		p.ports = make(map[uint16]struct{})
	}
	for i := 0; i < 65536-easyTierFirstPort; i++ {
		if port < easyTierFirstPort {
			port = easyTierFirstPort
		}
		if _, used := p.ports[port]; !used {
			p.ports[port] = struct{}{}
			return &easyTierPortLease{owner: p, port: port}, nil
		}
		port++
	}
	return nil, errors.New("EasyTier TCP ports exhausted")
}

type easyTierPortLease struct {
	owner *fixedPeer
	port  uint16
	once  sync.Once
}

func (l *easyTierPortLease) Accept() (net.Conn, error) { return nil, errNotPeer }
func (l *easyTierPortLease) Addr() net.Addr {
	return &net.TCPAddr{IP: net.IPv4zero, Port: int(l.port)}
}
func (l *easyTierPortLease) Close() error {
	l.once.Do(func() {
		l.owner.mu.Lock()
		delete(l.owner.ports, l.port)
		l.owner.mu.Unlock()
	})
	return nil
}
func (p *fixedPeer) LookupIP(_ context.Context, q platform.DNSQuery) ([]netip.Addr, error) {
	if q.Host == p.endpoint.Addr().String() && q.IPVersion != 6 {
		return []netip.Addr{p.endpoint.Addr()}, nil
	}
	return nil, errNotPeer
}
func (*fixedPeer) LookupTXT(context.Context, platform.DNSQuery) (string, error) {
	return "", errNotPeer
}
func (*fixedPeer) LookupSRV(context.Context, platform.DNSQuery) ([]*net.SRV, error) {
	return nil, errNotPeer
}
func (*fixedPeer) LocalAddrForRemote(context.Context, *net.UDPAddr, platform.SocketContext) (net.Addr, error) {
	return nil, errNotPeer
}
