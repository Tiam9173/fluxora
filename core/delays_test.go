package main

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

func TestRunDelayTargetsUsesBoundedWorkersAndKeepsOrder(t *testing.T) {
	targets := []DelayTarget{
		{Name: "first", Url: "https://fixture.invalid/1"},
		{Name: "second", Url: "https://fixture.invalid/2"},
		{Name: "third", Url: "https://fixture.invalid/3"},
		{Name: "fourth", Url: "https://fixture.invalid/4"},
	}
	started := make(chan struct{}, len(targets))
	release := make(chan struct{})
	var active atomic.Int32
	var peak atomic.Int32
	probe := func(ctx context.Context, target DelayTarget) Delay {
		current := active.Add(1)
		for previous := peak.Load(); current > previous; previous = peak.Load() {
			if peak.CompareAndSwap(previous, current) {
				break
			}
		}
		defer active.Add(-1)
		started <- struct{}{}
		select {
		case <-release:
			value := int32(0)
			switch target.Name {
			case "first":
				value = 11
			case "second":
				value = 22
			case "third":
				value = 33
			case "fourth":
				value = 44
			}
			return Delay{Name: target.Name, Url: target.Url, Value: value}
		case <-ctx.Done():
			return Delay{Name: target.Name, Url: target.Url, Value: -1}
		}
	}

	done := make(chan []Delay, 1)
	go func() {
		done <- runDelayTargets(context.Background(), targets, 2, probe, nil)
	}()
	for i := 0; i < 2; i++ {
		select {
		case <-started:
		case <-time.After(time.Second):
			close(release)
			t.Fatal("batch did not start the configured number of workers")
		}
	}
	close(release)
	results := <-done

	if got := peak.Load(); got != 2 {
		t.Fatalf("peak concurrency = %d, want 2", got)
	}
	if len(results) != len(targets) {
		t.Fatalf("result count = %d, want %d", len(results), len(targets))
	}
	for index, target := range targets {
		if results[index].Name != target.Name ||
			results[index].Url != target.Url ||
			results[index].Value != int32((index+1)*11) {
			t.Fatalf("result[%d] = %+v, want target %q in request order", index, results[index], target.Name)
		}
	}
}

func TestRunDelayTargetsRetainsUnstartedTargetsWhenCancelled(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	started := make(chan struct{}, 1)
	targets := []DelayTarget{
		{Name: "first", Url: "https://fixture.invalid/1"},
		{Name: "queued", Url: "https://fixture.invalid/2"},
	}
	probe := func(ctx context.Context, target DelayTarget) Delay {
		started <- struct{}{}
		<-ctx.Done()
		return Delay{Name: target.Name, Url: target.Url, Value: -1}
	}
	done := make(chan []Delay, 1)
	go func() {
		done <- runDelayTargets(ctx, targets, 1, probe, nil)
	}()
	select {
	case <-started:
	case <-time.After(time.Second):
		cancel()
		t.Fatal("first probe did not start")
	}
	cancel()
	results := <-done
	if len(results) != len(targets) {
		t.Fatalf("result count = %d, want %d", len(results), len(targets))
	}
	if results[0].Value != -1 || results[1].Value != -1 {
		t.Fatalf("cancelled batch retained non-failure results: %+v", results)
	}
}

func TestAsyncTestDelaysRejectsMalformedInput(t *testing.T) {
	for _, input := range []string{
		"{",
		`{"targets":[]}`,
		`{"targets":[null]}`,
		`{"targets":[{"name":"fixture"}],"timeout":9223372036854775807}`,
	} {
		result := make(chan string, 1)
		handleAsyncTestDelays(input, func(value string) {
			result <- value
		})
		select {
		case got := <-result:
			if got != "[]" {
				t.Fatalf("malformed input response = %q, want []", got)
			}
		case <-time.After(time.Second):
			t.Fatal("malformed batch request did not complete")
		}
	}
}

func delayFixtureGroup(t testing.TB, members []constant.Proxy) constant.Proxy {
	t.Helper()
	pd, err := provider.NewCompatibleProvider("fixture", members, provider.NewHealthCheck(members, "", 0, 0, true, nil))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = pd.Close() })
	group, err := outboundgroup.NewSelector(outboundgroup.GroupCommonOption{Name: "group"}, outboundgroup.SelectorOption{}, nil, []cp.ProxyProvider{pd})
	if err != nil {
		t.Fatal(err)
	}
	return adapter.NewProxy(group)
}

func TestDelayBatchPinsGroupMembershipAndDefaultURL(t *testing.T) {
	member := adapter.NewProxy(outbound.NewDirect())
	duplicate := adapter.NewProxy(outbound.NewDirect())
	global := adapter.NewProxy(outbound.NewDirect())
	oldProxies, oldProviders := tunnel.UpdateProxies(map[string]constant.Proxy{
		"group":  delayFixtureGroup(t, []constant.Proxy{member, duplicate}),
		"DIRECT": global,
	}, nil)
	t.Cleanup(func() { tunnel.UpdateProxies(oldProxies, oldProviders) })

	targets := []DelayTarget{
		{Name: "DIRECT", GroupName: "group"},
		{Name: "DIRECT", GroupName: "missing"},
		{Name: "DIRECT", Url: "https://fixture.invalid/204"},
	}
	snapshotDelayTargets(context.Background(), targets)
	if targets[0].proxy != member || targets[1].proxy != nil || targets[2].proxy != global {
		t.Fatal("group snapshot did not preserve first-match and exact source semantics")
	}
	if targets[0].Url != constant.DefaultTestURL || targets[2].Url != "https://fixture.invalid/204" {
		t.Fatal("wrong test URL in batch snapshot")
	}
}

func TestDelayBatchReportsEarlyResultsWithoutWaitingForSlowest(t *testing.T) {
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	targets := []DelayTarget{{Name: "slow"}, {Name: "fast"}, {Name: "failed"}}
	frames := make(chan [][2]int32, len(targets))
	finish := make(chan struct{})
	probe := func(ctx context.Context, target DelayTarget) Delay {
		switch target.Name {
		case "slow":
			select {
			case <-finish:
				return Delay{Value: 200}
			case <-ctx.Done():
				return Delay{Value: -1}
			}
		case "fast":
			return Delay{Value: 12}
		default:
			return Delay{Value: -1}
		}
	}
	done := make(chan []Delay, 1)
	go func() {
		done <- runDelayTargets(ctx, targets, 2, probe, func(values [][2]int32) {
			frames <- values
		})
	}()
	seen := map[int32]int32{}
	for len(seen) < 2 {
		select {
		case frame := <-frames:
			for _, pair := range frame {
				if _, duplicate := seen[pair[0]]; duplicate {
					t.Fatalf("duplicate progress for index %d", pair[0])
				}
				seen[pair[0]] = pair[1]
			}
		case <-ctx.Done():
			t.Fatal("no incremental results before final callback")
		}
	}
	close(finish)
	result := <-done
	if seen[1] != 12 || seen[2] != -1 || result[0].Value != 200 || result[1].Value != 12 || result[2].Value != -1 {
		t.Fatalf("progress %v inconsistent with ordered final %v", seen, result)
	}
}

func TestDelayBatchRetiredBeforeSnapshotDoesNotProbeNewConfig(t *testing.T) {
	proxy := &blockedDelayProxy{started: make(chan struct{})}
	old, providers := tunnel.UpdateProxies(map[string]constant.Proxy{"same": proxy}, nil)
	t.Cleanup(func() { tunnel.UpdateProxies(old, providers) })
	result := make(chan string, 1)
	runLock.Lock()
	handleAsyncTestDelays(`{"targets":[{"name":"same"}],"timeout":5000}`, func(raw string) { result <- raw })
	retireDelayProbes()
	runLock.Unlock()
	select {
	case <-proxy.started:
		t.Fatal("retired batch used the replacement profile")
	case <-result:
	case <-time.After(time.Second):
		t.Fatal("retired batch did not complete")
	}
}

func TestHandleAsyncTestDelaysUsesLoopbackCoreAndReportsMissingNodes(t *testing.T) {
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	t.Cleanup(func() {
		tunnel.UpdateProxies(oldProxies, oldProviders)
	})

	proxy := adapter.NewProxy(outbound.NewDirectWithOption(outbound.DirectOption{Name: "loopback"}))
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"loopback": proxy,
		"group":    delayFixtureGroup(t, []constant.Proxy{proxy}),
	}, oldProviders)
	origin := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	defer origin.Close()

	params, err := json.Marshal(TestDelaysParams{
		Targets: []DelayTarget{
			{Name: "loopback", GroupName: "group", Url: origin.URL},
			{Name: "missing", Url: origin.URL},
			{Name: "loopback", GroupName: "missing", Url: origin.URL},
		},
		Timeout:     2000,
		Concurrency: 2,
	})
	if err != nil {
		t.Fatal(err)
	}
	result := make(chan string, 1)
	handleAsyncTestDelays(string(params), func(value string) {
		result <- value
	})
	select {
	case raw := <-result:
		var delays []Delay
		if err := json.Unmarshal([]byte(raw), &delays); err != nil {
			t.Fatal(err)
		}
		if len(delays) != 3 {
			t.Fatalf("result count = %d, want 3", len(delays))
		}
		if delays[0].Name != "loopback" || delays[0].Url != origin.URL || delays[0].Value <= 0 {
			t.Fatalf("loopback probe = %+v, want a successful local response", delays[0])
		}
		if delays[1].Name != "missing" || delays[1].Value >= 0 {
			t.Fatalf("missing proxy result = %+v, want a failure", delays[1])
		}
		if delays[2].Value >= 0 {
			t.Fatal("missing group fell through to a global proxy")
		}
	case <-time.After(3 * time.Second):
		t.Fatal("loopback batch probe did not complete")
	}
}

func BenchmarkDelayGroupLookup(b *testing.B) {
	for _, size := range []int{100, 500, 1000, 5000} {
		b.Run(fmt.Sprint(size), func(b *testing.B) {
			targets := make([]DelayTarget, size)
			members := make([]constant.Proxy, size)
			for i := range targets {
				name := fmt.Sprintf("node-%04d", i)
				targets[i] = DelayTarget{Name: name, GroupName: "group", Url: "https://fixture.invalid"}
				members[i] = adapter.NewProxy(outbound.NewDirectWithOption(outbound.DirectOption{Name: name}))
			}
			old, providers := tunnel.UpdateProxies(map[string]constant.Proxy{
				"group": delayFixtureGroup(b, members),
			}, nil)
			b.Cleanup(func() { tunnel.UpdateProxies(old, providers) })
			b.Run("perTarget", func(b *testing.B) {
				for i := 0; i < b.N; i++ {
					for j := range targets {
						t := &targets[j]
						runLock.Lock()
						t.proxy = findDelayProxy(t.Name, t.GroupName)
						runLock.Unlock()
					}
				}
			})
			b.Run("snapshot", func(b *testing.B) {
				for i := 0; i < b.N; i++ {
					snapshotDelayTargets(context.Background(), targets)
				}
			})
			for i := range targets {
				if targets[i].proxy != members[i] {
					b.Fatalf("wrong target at index %d", i)
				}
			}
		})
	}
}
