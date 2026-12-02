package route

import (
	"context"
	"encoding/json"
	"strings"
	"testing"

	"github.com/metacubex/http"
	"github.com/metacubex/http/httptest"
	"github.com/metacubex/mihomo/component/resolver"
	coreDNS "github.com/metacubex/mihomo/dns"
	D "github.com/miekg/dns"
)

func TestDNSHistoryRequiresControllerAuthentication(t *testing.T) {
	for _, authorized := range []bool{false, true} {
		req := httptest.NewRequest(http.MethodGet, "/dns/events", nil)
		if authorized {
			req.Header.Set("Authorization", "Bearer history-test")
		}
		response := httptest.NewRecorder()
		router(false, "history-test", "", Cors{}).ServeHTTP(response, req)
		want := http.StatusUnauthorized
		if authorized {
			want = http.StatusOK
		}
		if response.Code != want {
			t.Fatalf("authorized=%v: status=%d, want %d", authorized, response.Code, want)
		}
		if authorized {
			var body struct {
				Enabled bool              `json:"enabled"`
				Events  []json.RawMessage `json:"events"`
			}
			if err := json.Unmarshal(response.Body.Bytes(), &body); err != nil {
				t.Fatal(err)
			}
			if body.Enabled || body.Events == nil || len(body.Events) != 0 {
				t.Fatalf("reading history must not enable recording: %s", response.Body.String())
			}
		}
	}
}

func TestDNSHistoryControlsAndAuthentication(t *testing.T) {
	coreDNS.SetEventRecording(false)
	coreDNS.ClearQueryEvents()
	t.Cleanup(func() { coreDNS.SetEventRecording(false); coreDNS.ClearQueryEvents() })
	for _, tc := range []struct {
		method, body, token string
		status              int
	}{
		{"POST", `{"enabled":true}`, "", 401},
		{"DELETE", "", "", 401},
		{"POST", `{"enabled":"true"}`, "history-test", 400},
		{"POST", `{"enabled":true}`, "history-test", 200},
		{"GET", "", "history-test", 200},
		{"DELETE", "", "history-test", 200},
		{"POST", `{"enabled":false}`, "history-test", 200},
	} {
		req := httptest.NewRequest(tc.method, "/dns/events", strings.NewReader(tc.body))
		req.Header.Set("Authorization", "Bearer "+tc.token)
		w := httptest.NewRecorder()
		router(false, "history-test", "", Cors{}).ServeHTTP(w, req)
		if w.Code != tc.status {
			t.Fatalf("%s: status=%d want=%d", tc.method, w.Code, tc.status)
		}
		if w.Code == 200 && w.Header().Get("Cache-Control") != "no-store" {
			t.Fatal("history can be cached")
		}
	}
	if coreDNS.QueryEvents().Enabled {
		t.Fatal("stop did not disable capture")
	}
}

type controllerDNSResolver struct {
	resolver.Resolver
	exchange func(context.Context, *D.Msg) (*D.Msg, error)
}

func (r controllerDNSResolver) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	return r.exchange(ctx, m)
}

func TestDNSQueryCancellationAndHistorySeparation(t *testing.T) {
	previous := resolver.DefaultResolver
	t.Cleanup(func() {
		resolver.DefaultResolver = previous
		coreDNS.SetEventRecording(false)
		coreDNS.ClearQueryEvents()
	})
	coreDNS.ClearQueryEvents()
	coreDNS.SetEventRecording(true)
	calls := 0
	resolver.DefaultResolver = controllerDNSResolver{exchange: func(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
		calls++
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		return new(D.Msg).SetReply(msg), nil
	}}
	for _, tc := range []struct {
		target    string
		cancelled bool
		status    int
	}{
		{"/dns/query?name=example.test&type=aaaa", false, 200},
		{"/dns/query?name=example.test&type=TXT", true, 500},
		{"/dns/query?name=&type=A", false, 400},
	} {
		ctx, cancel := context.WithCancel(context.Background())
		if tc.cancelled {
			cancel()
		}
		req := httptest.NewRequest("GET", tc.target, nil).WithContext(ctx)
		w := httptest.NewRecorder()
		router(false, "", "", Cors{}).ServeHTTP(w, req)
		cancel()
		if w.Code != tc.status {
			t.Fatalf("%s: status=%d want=%d", tc.target, w.Code, tc.status)
		}
	}
	if calls != 2 {
		t.Fatalf("resolver calls=%d", calls)
	}
	if len(coreDNS.QueryEvents().Events) != 0 {
		t.Fatal("active lookup was recorded as passive traffic")
	}
}
