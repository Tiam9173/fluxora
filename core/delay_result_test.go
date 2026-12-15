package main

import (
	"context"
	"encoding/json"
	"net"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

type blockedDelayProxy struct {
	constant.Proxy
	started chan struct{}
}

func (p *blockedDelayProxy) URLTest(ctx context.Context, _ string, _ utils.IntRanges[uint16]) (uint16, error) {
	close(p.started)
	<-ctx.Done()
	return 0, ctx.Err()
}

func TestStopCancelsActiveAndQueuedDelayProbes(t *testing.T) {
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	p := &blockedDelayProxy{started: make(chan struct{})}
	tunnel.UpdateProxies(map[string]constant.Proxy{"fixture": p}, nil)
	result := make(chan string, 2)
	params := `{"proxy-name":"fixture","timeout":5000,"test-url":"https://fixture.invalid/204"}`
	handleAsyncTestDelay(params, func(raw string) { result <- raw })
	select {
	case <-p.started:
	case <-time.After(time.Second):
		t.Fatal("probe did not start")
	}
	// Occupy the remaining slots so the second request is waiting when stopped.
	for i := 1; i < cap(delayTestSlots); i++ {
		delayTestSlots <- struct{}{}
	}
	defer func() {
		for i := 1; i < cap(delayTestSlots); i++ {
			<-delayTestSlots
		}
	}()
	handleAsyncTestDelay(params, func(raw string) { result <- raw })
	handleStopListener() // Isolated process: no listeners or VPN were started.
	for i := 0; i < 2; i++ {
		select {
		case <-result:
		case <-time.After(time.Second):
			t.Fatal("stopped Core retained obsolete delay work")
		}
	}
}

func TestProviderDelayUsesRequestedGroupMembership(t *testing.T) {
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	t.Cleanup(func() { tunnel.UpdateProxies(oldProxies, oldProviders) })
	newProvider := func(name string) cp.ProxyProvider {
		pd, err := provider.ParseProxyProvider(name, map[string]any{
			"type": "inline", "payload": []map[string]any{{"name": "same node", "type": "direct"}},
		}, tunnel.Tunnel)
		if err != nil {
			t.Fatal(err)
		}
		if closer, ok := pd.(interface{ Close() error }); ok {
			t.Cleanup(func() { _ = closer.Close() })
		}
		return pd
	}
	a, b := newProvider("source-a"), newProvider("source-b")
	group, err := outboundgroup.NewSelector(outboundgroup.GroupCommonOption{Name: "group-b"}, outboundgroup.SelectorOption{}, adapter.NewProxy(outbound.NewDirect()), []cp.ProxyProvider{b})
	if err != nil {
		t.Fatal(err)
	}
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"group-b": adapter.NewProxy(group), "same node": a.Proxies()[0],
	}, map[string]cp.ProxyProvider{"source-a": a, "source-b": b})
	if got := findDelayProxy("same node", "group-b"); got != b.Proxies()[0] {
		t.Fatal("tested a different provider's duplicate name")
	}
	if got := findDelayProxy("same node", "missing-group"); got != nil {
		t.Fatal("stale group silently tested an unrelated node")
	}
	if got := findDelayProxy("same node", ""); got != a.Proxies()[0] {
		t.Fatal("legacy lookup changed")
	}
	if got := findDelayHop(DelayHop{Name: "same node", Provider: "source-b"}); got != b.Proxies()[0] {
		t.Fatal("picker used the wrong source")
	}
	if findDelayHop(DelayHop{Name: "same node", Provider: "missing"}) != nil {
		t.Fatal("missing provider fell through to the top-level node")
	}
	tunnel.UpdateProxies(map[string]constant.Proxy{}, map[string]cp.ProxyProvider{"source-b": b})
	if findDelayHop(DelayHop{Name: "same node"}) != nil {
		t.Fatal("missing top-level node fell through to a provider")
	}
	if got := findDelayProxy("same node", ""); got != b.Proxies()[0] {
		t.Fatal("provider-only node was not found")
	}
	hc := provider.NewHealthCheck(a.Proxies(), "", 0, 0, true, nil)
	members, err := provider.NewCompatibleProvider("source-b", a.Proxies(), hc)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = members.Close() })
	tunnel.UpdateProxies(nil, map[string]cp.ProxyProvider{"source-b": members})
	if findDelayHop(DelayHop{Name: "same node", Provider: "source-b"}) != nil {
		t.Fatal("a group with the old provider's name replaced its node")
	}
}

func TestPickerDelayDoesNotPublishNameOnlyResults(t *testing.T) {
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	defer tunnel.UpdateProxies(oldProxies, oldProviders)
	proxy := adapter.NewProxy(outbound.NewDirect())
	tunnel.UpdateProxies(map[string]constant.Proxy{"fixture": proxy}, nil)
	origin := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	defer origin.Close()
	params, err := json.Marshal(TestDelayParams{Hop: &DelayHop{Name: "fixture"}, TestUrl: origin.URL, Timeout: 2000})
	if err != nil {
		t.Fatal(err)
	}
	result := make(chan string, 1)
	handleAsyncTestDelay(string(params), func(s string) { result <- s })
	select {
	case raw := <-result:
		var delay Delay
		if err := json.Unmarshal([]byte(raw), &delay); err != nil || delay.Name != "fixture" || delay.Value <= 0 || delay.Url != origin.URL {
			t.Fatalf("invalid scoped response: %s", raw)
		}
		if len(proxy.DelayHistory()) != 0 {
			t.Fatal("isolated probe updated shared health history")
		}
	case <-time.After(3 * time.Second):
		t.Fatal("picker delay did not complete")
	}
}

func TestUiDelayValue(t *testing.T) {
	for _, test := range []struct {
		input uint16
		want  int32
	}{
		{input: 0, want: -1},
		{input: 65535, want: -1},
		{input: 65534, want: 65534},
		{input: 187, want: 187},
	} {
		if got := uiDelayValue(test.input); got != test.want {
			t.Errorf("uiDelayValue(%d) = %d, want %d", test.input, got, test.want)
		}
	}
}

func TestAsyncDelayReportsDeadlineWithoutChangingNumericResult(t *testing.T) {
	proxies, providers := tunnel.Proxies(), tunnel.Providers()
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"DIRECT": adapter.NewProxy(outbound.NewDirect()),
	}, nil)
	t.Cleanup(func() { tunnel.UpdateProxies(proxies, providers) })

	origin := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
		if req.URL.Path == "/wait" {
			<-req.Context().Done()
			return
		}
		w.WriteHeader(http.StatusNoContent)
	}))
	t.Cleanup(origin.Close)
	untrustedTLS := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	t.Cleanup(untrustedTLS.Close)
	closed, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	refusedURL := "http://" + closed.Addr().String()
	if err := closed.Close(); err != nil {
		t.Fatal(err)
	}

	for _, tc := range []struct {
		name, url string
		timeout   int64
		success   bool
		timedOut  bool
	}{
		{"success", origin.URL, 2000, true, false},
		{"refused", refusedURL, 2000, false, false},
		{"certificateRejected", untrustedTLS.URL, 2000, false, false},
		{"timeout", origin.URL + "/wait", 200, false, true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			payload, err := json.Marshal(TestDelayParams{ProxyName: "DIRECT", TestUrl: tc.url, Timeout: tc.timeout})
			if err != nil {
				t.Fatal(err)
			}
			result := make(chan string, 1)
			handleAsyncTestDelay(string(payload), func(data string) { result <- data })
			select {
			case response := <-result:
				var got struct {
					Value    int32 `json:"value"`
					TimedOut *bool `json:"timedOut"`
				}
				if err := json.Unmarshal([]byte(response), &got); err != nil {
					t.Fatal(err)
				}
				if (tc.success && got.Value <= 0) || (!tc.success && got.Value != -1) {
					t.Fatalf("unexpected numeric result %s", response)
				}
				if (tc.timedOut && (got.TimedOut == nil || !*got.TimedOut)) || (!tc.timedOut && got.TimedOut != nil) {
					t.Fatalf("unexpected timeout field %s", response)
				}
			case <-time.After(5 * time.Second):
				t.Fatal("no delay callback")
			}
		})
	}
}
