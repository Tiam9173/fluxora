package dns

import (
	"context"
	"io"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
	D "github.com/miekg/dns"
)

func TestResetConnectionClosesPolicyTransports(t *testing.T) {
	main := NameServer{Net: "tls", Addr: "192.0.2.1:853"}
	policy := NameServer{Net: "tls", Addr: "192.0.2.2:853"}
	proxyPolicy := NameServer{Net: "tls", Addr: "192.0.2.3:853"}
	rs := NewResolver(Config{
		Main:               []NameServer{main},
		ProxyServer:        []NameServer{main},
		DirectServer:       []NameServer{main},
		Policy:             []Policy{{Domain: "policy.test", NameServers: []NameServer{policy}}},
		ProxyServerPolicy:  []Policy{{Domain: "proxy.test", NameServers: []NameServer{proxyPolicy}}},
		DirectFollowPolicy: true,
	})

	question := new(D.Msg).SetQuestion("policy.test.", D.TypeA)
	policyClient := rs.matchPolicy(question)[0]
	if rs.DirectResolver.matchPolicy(question)[0] != policyClient {
		t.Fatal("direct resolver does not share the main DNS policy")
	}

	question.SetQuestion("proxy.test.", D.TypeA)
	clients := map[string]dnsClient{
		"main":         rs.main[0],
		"policy":       policyClient,
		"proxy policy": rs.ProxyResolver.matchPolicy(question)[0],
	}
	peers := make(map[string]net.Conn, len(clients))
	for name, client := range clients {
		conn, peer := net.Pipe()
		t.Cleanup(func() {
			_ = conn.Close()
			_ = peer.Close()
		})
		client.(*dnsOverTLS).connections.PushBack(conn)
		peers[name] = peer
		if err := peer.SetReadDeadline(time.Now().Add(time.Second)); err != nil {
			t.Fatalf("%s: %v", name, err)
		}
	}

	rs.ResetConnection()
	for name, peer := range peers {
		if _, err := peer.Read(make([]byte, 1)); err != io.EOF {
			t.Errorf("%s: read error = %v, want EOF", name, err)
		}
	}
}

func TestResetConnectionForgetsInflightLookups(t *testing.T) {
	resolver := &Resolver{}
	oldStarted := make(chan struct{})
	releaseOld := make(chan struct{})
	newStarted := make(chan struct{})
	var oldCalls atomic.Int32
	var newCalls atomic.Int32
	var releaseOnce sync.Once
	defer releaseOnce.Do(func() { close(releaseOld) })

	oldResult := resolver.group.DoChan("same.example.", func() (*D.Msg, error) {
		oldCalls.Add(1)
		close(oldStarted)
		<-releaseOld
		return new(D.Msg), nil
	})
	select {
	case <-oldStarted:
	case <-time.After(time.Second):
		t.Fatal("old lookup did not start")
	}

	resolver.ResetConnection()
	newResult := resolver.group.DoChan("same.example.", func() (*D.Msg, error) {
		newCalls.Add(1)
		close(newStarted)
		return new(D.Msg), nil
	})
	select {
	case <-newStarted:
	case <-time.After(time.Second):
		t.Fatal("lookup after network reset joined the stale in-flight request")
	}

	if got := oldCalls.Load(); got != 1 {
		t.Fatalf("old lookup calls = %d, want 1", got)
	}
	if got := newCalls.Load(); got != 1 {
		t.Fatalf("new lookup calls = %d, want 1", got)
	}
	<-newResult
	releaseOnce.Do(func() { close(releaseOld) })
	<-oldResult
}

type delayedResetClient struct {
	started chan struct{}
	release chan struct{}
	calls   atomic.Int32
}

func (*delayedResetClient) Address() string  { return "reset.test" }
func (*delayedResetClient) ResetConnection() {}

func (c *delayedResetClient) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	call := c.calls.Add(1)
	if call == 1 {
		close(c.started)
		select {
		case <-c.release:
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
	reply := new(D.Msg).SetReply(m)
	reply.Answer = []D.RR{&D.A{
		Hdr: D.RR_Header{Name: m.Question[0].Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 300},
		A:   net.IPv4(192, 0, 2, byte(call)),
	}}
	return reply, nil
}

func TestResetConnectionRejectsStaleCacheWrite(t *testing.T) {
	ns := []NameServer{{Net: "udp", Addr: "127.0.0.1:53"}}
	rs := NewResolver(Config{Main: ns, ProxyServer: ns, DirectServer: ns, Default: ns})
	if len(rs.resetPeers) != 4 {
		t.Fatal("expected main, proxy, direct and bootstrap resolvers")
	}
	for i, r := range rs.resetPeers {
		t.Run([]string{"main", "proxy", "direct", "bootstrap"}[i], func(t *testing.T) {
			checkResetCache(t, r, rs.ResetConnection)
		})
	}
}

func checkResetCache(t *testing.T, r *Resolver, reset func()) {
	client := &delayedResetClient{started: make(chan struct{}), release: make(chan struct{})}
	var once sync.Once
	release := func() { once.Do(func() { close(client.release) }) }
	defer release()
	r.main = []dnsClient{client}
	m := new(D.Msg).SetQuestion("stale.example.", D.TypeA)
	done := make(chan error, 1)
	go func() {
		_, err := r.ExchangeContext(context.Background(), m.Copy())
		done <- err
	}()
	select {
	case <-client.started:
	case <-time.After(time.Second):
		t.Fatal("first query did not start")
	}
	reset()
	check := func() {
		t.Helper()
		if ip := queryTestDNS(t, r, m).Answer[0].(*D.A).A.String(); ip != "192.0.2.2" {
			t.Fatalf("got %s, want the post-reset answer", ip)
		}
	}
	check()
	release()
	if err := <-done; err != nil {
		t.Fatal(err)
	}
	check()
	if client.calls.Load() != 2 {
		t.Fatal("expected a cache hit after the old query completed")
	}
}

func TestFakeIPDisableMappingOnReload(t *testing.T) {
	ip := netip.MustParseAddr("192.0.2.8")
	old := NewEnhancer(EnhancerConfig{EnhancedMode: C.DNSMapping})
	old.InsertHostByIP(ip, "filtered.example")
	for _, mode := range []C.DNSMode{C.DNSMapping, C.DNSFakeIP} {
		for _, disable := range []bool{false, true} {
			next := NewEnhancer(EnhancerConfig{EnhancedMode: mode, FakeIPDisableMapping: disable})
			next.PatchFrom(old)
			if _, ok := next.FindHostByIP(ip); ok != (mode != C.DNSFakeIP || !disable) {
				t.Errorf("incorrect mapping inheritance for mode=%v disable=%v", mode, disable)
			}
		}
	}
}
