package route

import (
	"context"
	"encoding/json"
	"errors"
	"net"
	"net/url"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/http/httptest"
	"github.com/metacubex/mihomo/component/resolver"
	coreDNS "github.com/metacubex/mihomo/dns"
	D "github.com/miekg/dns"
)

func TestDNSDiagnosticCustomResolverAndTCPRetry(t *testing.T) {
	previous := resolver.DefaultResolver
	resolver.DefaultResolver = nil // Custom queries do not need profile DNS enabled.
	t.Cleanup(func() { resolver.DefaultResolver = previous; coreDNS.ResetQueryEvents() })
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	packet, err := net.ListenPacket("udp", listener.Addr().String())
	if err != nil {
		listener.Close()
		t.Fatal(err)
	}
	handler := D.HandlerFunc(func(w D.ResponseWriter, request *D.Msg) {
		reply := new(D.Msg).SetReply(request)
		if w.LocalAddr().Network() == "udp" {
			reply.Truncated = true
		} else {
			reply.Answer = []D.RR{&D.A{Hdr: D.RR_Header{Name: request.Question[0].Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 120}, A: net.IPv4(192, 0, 2, 42)}}
		}
		_ = w.WriteMsg(reply)
	})
	udp := &D.Server{PacketConn: packet, Handler: handler}
	tcp := &D.Server{Listener: listener, Handler: handler}
	ready := make(chan struct{}, 2)
	udp.NotifyStartedFunc = func() { ready <- struct{}{} }
	tcp.NotifyStartedFunc = udp.NotifyStartedFunc
	go udp.ActivateAndServe()
	go tcp.ActivateAndServe()
	<-ready
	<-ready
	t.Cleanup(func() { _ = udp.Shutdown(); _ = tcp.Shutdown() })
	coreDNS.SetEventRecording(true)
	w := httptest.NewRecorder()
	queryDNS(w, httptest.NewRequest("GET", "/dns/query?name=custom.example&type=A&source=custom&server="+url.QueryEscape(listener.Addr().String()), nil))
	var body struct {
		Source     string
		DurationMs *float64
		Answer     []struct {
			Data string
			TTL  int
		}
	}
	if err := json.Unmarshal(w.Body.Bytes(), &body); err != nil {
		t.Fatal(err)
	}
	// A loopback exchange can complete within one Windows clock tick. Require
	// the timing field and a nonnegative duration, not a fictitious minimum.
	if w.Code != 200 || body.Source != "custom" || body.DurationMs == nil || *body.DurationMs < 0 || len(body.Answer) != 1 || body.Answer[0].Data != "192.0.2.42" || body.Answer[0].TTL != 120 {
		t.Fatalf("query response: %d %s", w.Code, w.Body.String())
	}
	if len(coreDNS.QueryEvents().Events) != 0 || resolver.DefaultResolver != nil {
		t.Fatal("diagnostic changed profile or passive history")
	}
}

func TestDNSDiagnosticServerValidation(t *testing.T) {
	for _, server := range []string{"1.1.1.1", "[::1]:5353", "2001:db8::1", "tcp://127.0.0.1:53", "tls://dns.example", "https://dns.example/dns-query", "quic://dns.example:853"} {
		if _, err := coreDNS.ParseDiagnosticServer(server); err != nil {
			t.Errorf("valid %q: %v", server, err)
		}
	}
	for _, server := range []string{"", "https://user:secret@dns.example/path", "https://dns.example/path?token=secret", "https://dns.example/path#DIRECT", "http://dns.example", "file:///etc/hosts", "udp://127.0.0.1:0", "udp://127.0.0.1:65536", "udp://127.0.0.1/path", "bad\nserver"} {
		w := httptest.NewRecorder()
		queryDNS(w, httptest.NewRequest("GET", "/dns/query?name=example.test&source=custom&server="+url.QueryEscape(server), nil))
		if w.Code != 400 || strings.Contains(w.Body.String(), "secret") {
			t.Errorf("invalid %q: %d %s", server, w.Code, w.Body.String())
		}
	}
}

func TestDNSDiagnosticPreservesEDNSText(t *testing.T) {
	previous := resolver.DefaultResolver
	t.Cleanup(func() { resolver.DefaultResolver = previous })
	opt := &D.OPT{Hdr: D.RR_Header{Name: ".", Rrtype: D.TypeOPT}}
	opt.SetUDPSize(1232)
	opt.SetDo()
	opt.Option = []D.EDNS0{
		&D.EDNS0_PADDING{Padding: make([]byte, 512)},
		&D.EDNS0_COOKIE{Code: D.EDNS0COOKIE, Cookie: "0123456789abcdef"},
	}
	resolver.DefaultResolver = controllerDNSResolver{exchange: func(_ context.Context, request *D.Msg) (*D.Msg, error) {
		reply := new(D.Msg).SetReply(request)
		reply.Extra = []D.RR{opt}
		return reply, nil
	}}
	w := httptest.NewRecorder()
	queryDNS(w, httptest.NewRequest("GET", "/dns/query?name=example.test", nil))
	var body struct {
		Additional []struct{ Data string }
	}
	if err := json.Unmarshal(w.Body.Bytes(), &body); err != nil {
		t.Fatal(err)
	}
	if w.Code != 200 || len(body.Additional) != 1 || body.Additional[0].Data != opt.String() {
		t.Fatalf("EDNS text was truncated: %s", w.Body.String())
	}
}

func TestDNSDiagnosticCancellationAndRedaction(t *testing.T) {
	previous := resolver.DefaultResolver
	t.Cleanup(func() { resolver.DefaultResolver = previous })
	resolver.DefaultResolver = controllerDNSResolver{exchange: func(_ context.Context, _ *D.Msg) (*D.Msg, error) {
		return nil, errors.New("https://user:secret@private.example/path")
	}}
	failed := httptest.NewRecorder()
	queryDNS(failed, httptest.NewRequest("GET", "/dns/query?name=example.test", nil))
	if failed.Code != 500 || strings.Contains(failed.Body.String(), "secret") || strings.Contains(failed.Body.String(), "private.example") {
		t.Fatal("resolver error leaked details")
	}
	for _, source := range []string{"system", "custom"} {
		ctx, cancel := context.WithCancel(context.Background())
		cancel()
		w := httptest.NewRecorder()
		started := time.Now()
		queryDNS(w, httptest.NewRequest("GET", "/dns/query?name=example.test&source="+source+"&server=127.0.0.1:53", nil).WithContext(ctx))
		if w.Code != 500 || !strings.Contains(w.Body.String(), "cancelled") || time.Since(started) > time.Second {
			t.Fatalf("cancelled %s: %d %s", source, w.Code, w.Body.String())
		}
	}
	w := httptest.NewRecorder()
	queryDNS(w, httptest.NewRequest("GET", "/dns/query?name=example.test&source=unknown", nil))
	if w.Code != 400 {
		t.Fatal("unknown source accepted")
	}
}
