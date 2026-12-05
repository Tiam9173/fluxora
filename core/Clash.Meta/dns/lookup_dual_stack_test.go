package dns

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"testing"
	"time"

	D "github.com/miekg/dns"
)

// A real loopback DNS peer holds one address family until cleanup. A usable
// answer from the other family must not wait for that family's full timeout.
func TestLookupIPUsesReadyAddressFamily(t *testing.T) {
	for _, slowType := range []uint16{D.TypeA, D.TypeAAAA} {
		t.Run(D.TypeToString[slowType], func(t *testing.T) {
			conn, err := net.ListenPacket("udp4", "127.0.0.1:0")
			if err != nil {
				t.Fatal(err)
			}
			release := make(chan struct{})
			ready := make(chan struct{})
			server := &D.Server{PacketConn: conn, Handler: D.HandlerFunc(func(w D.ResponseWriter, req *D.Msg) {
				q := req.Question[0]
				if q.Qtype == slowType {
					<-release
				}
				reply := new(D.Msg).SetReply(req)
				h := D.RR_Header{Name: q.Name, Rrtype: q.Qtype, Class: D.ClassINET, Ttl: 60}
				if q.Qtype == D.TypeA {
					reply.Answer = []D.RR{&D.A{Hdr: h, A: net.ParseIP("192.0.2.1")}}
				} else {
					reply.Answer = []D.RR{&D.AAAA{Hdr: h, AAAA: net.ParseIP("2001:db8::1")}}
				}
				_ = w.WriteMsg(reply)
			})}
			server.NotifyStartedFunc = func() { close(ready) }
			serverDone := make(chan error, 1)
			go func() { serverDone <- server.ActivateAndServe() }()
			<-ready
			defer func() {
				close(release)
				_ = server.Shutdown()
				if err := <-serverDone; err != nil {
					t.Error(err)
				}
			}()
			r := NewResolver(Config{Main: []NameServer{{Net: "udp", Addr: conn.LocalAddr().String()}}, IPv6: true, IPv6Timeout: 20}).Resolver
			ctx, cancel := context.WithTimeout(context.Background(), 250*time.Millisecond)
			defer cancel()
			started := time.Now()
			ips, err := r.LookupIP(ctx, "first-connection.test")
			want := netip.MustParseAddr("2001:db8::1")
			if slowType == D.TypeAAAA {
				want = netip.MustParseAddr("192.0.2.1")
			}
			if err != nil || len(ips) != 1 || ips[0] != want || ctx.Err() != nil {
				t.Fatalf("lookup blocked on the other family: ips=%v err=%v ctx=%v elapsed=%s", ips, err, ctx.Err(), time.Since(started))
			}
			t.Logf("ready-family lookup: %s", time.Since(started))
		})
	}
}

func TestLookupIPPreservesBothFamiliesAndCancellation(t *testing.T) {
	addr, _ := startTestDNS(t, nil)
	r := testResolver(addr, "lru")
	ips, err := r.LookupIP(context.Background(), "dual.test")
	if err != nil || len(ips) != 2 || ips[0].String() != "192.0.2.1" || ips[1].String() != "2001:db8::1" {
		t.Fatalf("dual answer=%v, err=%v", ips, err)
	}
	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	if _, err := r.LookupIP(ctx, "canceled.test"); !errors.Is(err, context.Canceled) {
		t.Fatalf("canceled lookup returned %v", err)
	}
}
