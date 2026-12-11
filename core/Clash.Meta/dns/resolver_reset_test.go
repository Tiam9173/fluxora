package dns

import (
	"io"
	"net"
	"sync"
	"sync/atomic"
	"testing"
	"time"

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
