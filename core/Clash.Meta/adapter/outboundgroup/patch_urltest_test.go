package outboundgroup

import (
	"context"
	"math"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
)

type urlTestFakeProvider struct {
	P.ProxyProvider
	proxies []C.Proxy
}

func (f *urlTestFakeProvider) Name() string               { return "fixture" }
func (f *urlTestFakeProvider) VehicleType() P.VehicleType { return P.File }
func (f *urlTestFakeProvider) Proxies() []C.Proxy         { return f.proxies }
func (f *urlTestFakeProvider) Version() uint32            { return 1 }
func (f *urlTestFakeProvider) Touch()                     {}
func (f *urlTestFakeProvider) HealthCheckURL() string     { return "" }

func urlTestProxy(name string) C.Proxy {
	return adapter.NewProxy(outbound.NewDirectWithOption(outbound.DirectOption{Name: name}))
}

type deadURLTestProxy struct {
	C.Proxy
	name string
}

func (p deadURLTestProxy) Name() string                      { return p.name }
func (p deadURLTestProxy) AliveForTestUrl(string) bool       { return false }
func (p deadURLTestProxy) LastDelayForTestUrl(string) uint16 { return math.MaxUint16 }

type measuredURLTestProxy struct {
	C.Proxy
	name  string
	delay uint16
}

func (p measuredURLTestProxy) Name() string                      { return p.name }
func (p measuredURLTestProxy) AliveForTestUrl(string) bool       { return true }
func (p measuredURLTestProxy) LastDelayForTestUrl(string) uint16 { return p.delay }

func TestURLTestKeepsItsLastMemberWhenEveryCandidateIsUnhealthy(t *testing.T) {
	first := deadURLTestProxy{name: "first"}
	previous := deadURLTestProxy{name: "previous"}
	group, err := NewURLTest(
		GroupCommonOption{Name: "auto", URL: "https://probe.invalid"},
		URLTestOption{},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{first, previous}}},
	)
	if err != nil {
		t.Fatal(err)
	}
	group.fastNode = previous

	if got := group.Now(); got != "previous" {
		t.Fatalf("unhealthy group pick = %q, want previous", got)
	}
}

func TestURLTestHonorsToleranceWhenPreviousPickIsFirstProxy(t *testing.T) {
	first := measuredURLTestProxy{name: "first", delay: 100}
	slightlyFaster := measuredURLTestProxy{name: "slightly-faster", delay: 90}
	group, err := NewURLTest(
		GroupCommonOption{Name: "auto", URL: "https://probe.invalid"},
		URLTestOption{Tolerance: 50},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{first, slightlyFaster}}},
	)
	if err != nil {
		t.Fatal(err)
	}
	group.fastNode = first

	if got := group.Now(); got != "first" {
		t.Fatalf("pick within tolerance = %q, want previous node first", got)
	}
}

func TestURLTestToleranceDoesNotOverflowNearMaximumDelay(t *testing.T) {
	first := measuredURLTestProxy{name: "first", delay: math.MaxUint16 - 5}
	slightlyFaster := measuredURLTestProxy{name: "slightly-faster", delay: math.MaxUint16 - 15}
	group, err := NewURLTest(
		GroupCommonOption{Name: "auto", URL: "https://probe.invalid"},
		URLTestOption{Tolerance: 50},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{first, slightlyFaster}}},
	)
	if err != nil {
		t.Fatal(err)
	}
	group.fastNode = first

	if got := group.Now(); got != "first" {
		t.Fatalf("pick within tolerance near maximum delay = %q, want previous node first", got)
	}
}

func TestURLTestRechecksAnUnmeasuredPickAfterOneSecond(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	defer server.Close()

	first, measured := urlTestProxy("first"), urlTestProxy("measured")
	group, err := NewURLTest(
		GroupCommonOption{Name: "auto", URL: server.URL},
		URLTestOption{},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{first, measured}}},
	)
	if err != nil {
		t.Fatal(err)
	}
	if got := group.Now(); got != "first" {
		t.Fatalf("initial unmeasured pick = %q, want first", got)
	}

	if _, err := measured.URLTest(context.Background(), server.URL, nil); err != nil {
		t.Fatal(err)
	}
	if got := group.Now(); got != "first" {
		t.Fatalf("unmeasured pick changed before hold elapsed: %q", got)
	}

	time.Sleep(unmeasuredPickHold)
	if got := group.Now(); got != "measured" {
		t.Fatalf("pick after a measured candidate appeared = %q, want measured", got)
	}
}

func TestURLTestKeepsAnExistingMeasuredPickDuringTheHold(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	defer server.Close()

	first, second := urlTestProxy("first"), urlTestProxy("second")
	if _, err := first.URLTest(context.Background(), server.URL, nil); err != nil {
		t.Fatal(err)
	}
	group, err := NewURLTest(
		GroupCommonOption{Name: "auto", URL: server.URL},
		URLTestOption{},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{first, second}}},
	)
	if err != nil {
		t.Fatal(err)
	}
	if got := group.Now(); got != "first" {
		t.Fatalf("initial measured pick = %q, want first", got)
	}
	if _, err := second.URLTest(context.Background(), server.URL, nil); err != nil {
		t.Fatal(err)
	}

	time.Sleep(unmeasuredPickHold)
	if got := group.Now(); got != "first" {
		t.Fatalf("measured pick changed during the hold: %q", got)
	}
}
