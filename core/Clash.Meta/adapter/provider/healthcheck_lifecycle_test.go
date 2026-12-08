package provider

import (
	"context"
	"fmt"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	C "github.com/metacubex/mihomo/constant"
)

type lifecycleProbe struct {
	C.Proxy
	calls   atomic.Int32
	started chan struct{}
	release chan struct{}
}

func (p *lifecycleProbe) Name() string                      { return "lifecycle-probe" }
func (p *lifecycleProbe) AliveForTestUrl(string) bool       { return true }
func (p *lifecycleProbe) LastDelayForTestUrl(string) uint16 { return 42 }
func (p *lifecycleProbe) URLTest(ctx context.Context, _ string, _ utils.IntRanges[uint16]) (uint16, error) {
	p.calls.Add(1)
	if p.started != nil {
		p.started <- struct{}{}
	}
	if p.release != nil {
		select {
		case <-p.release:
		case <-ctx.Done():
		}
	}
	return 42, ctx.Err()
}

func TestOverlappingHealthChecksShareProbeWithoutSharingCancellation(t *testing.T) {
	p := &lifecycleProbe{started: make(chan struct{}, 2), release: make(chan struct{})}
	a := NewHealthCheck([]C.Proxy{p}, "https://fixture.invalid/204", 5000, 0, false, nil)
	b := NewHealthCheck([]C.Proxy{p}, "https://fixture.invalid/204", 5000, 0, false, nil)
	defer a.close()
	defer b.close()
	defer close(p.release)
	first, second := make(chan struct{}), make(chan struct{})
	go func() { a.check(); close(first) }()
	<-p.started
	go func() { b.check(); close(second) }()
	select {
	case <-p.started:
		t.Fatal("overlapping providers opened a duplicate probe")
	case <-time.After(50 * time.Millisecond):
	}
	a.close()
	select {
	case <-first:
	case <-time.After(time.Second):
		t.Fatal("closed provider still waits for another provider's probe")
	}
	select {
	case <-second:
		t.Fatal("one provider's cancellation cancelled another provider's probe")
	default:
	}
	p.release <- struct{}{}
	select {
	case <-second:
	case <-time.After(time.Second):
		t.Fatal("remaining provider did not finish")
	}
	if p.calls.Load() != 1 {
		t.Fatalf("performed %d probes", p.calls.Load())
	}
}

func TestClosedHealthCheckDoesNotProbe(t *testing.T) {
	p := &lifecycleProbe{}
	hc := NewHealthCheck([]C.Proxy{p, p, p}, "https://fixture.invalid/204", 100, 0, false, nil)
	hc.close()
	hc.check()
	if got := p.calls.Load(); got != 0 {
		t.Fatalf("closed health check started %d obsolete probes", got)
	}
}

func TestHealthCheckConcurrentUpdates(t *testing.T) {
	p := &lifecycleProbe{}
	hc := NewHealthCheck([]C.Proxy{p}, "https://fixture.invalid/204", 100, 0, false, nil)
	defer hc.close()
	var wg sync.WaitGroup
	wg.Add(3)
	go func() {
		defer wg.Done()
		for i := 0; i < 1000; i++ {
			hc.setProxies([]C.Proxy{p})
		}
	}()
	go func() {
		defer wg.Done()
		for i := 0; i < 1000; i++ {
			hc.registerHealthCheckTask("https://fixture.invalid/extra", nil, "lifecycle", 0)
		}
	}()
	go func() {
		defer wg.Done()
		for i := 0; i < 1000; i++ {
			hc.check()
		}
	}()
	wg.Wait()
}

func TestHealthProbeGlobalBudgetAndFreshRetry(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	started, release := make(chan struct{}, 80), make(chan struct{})
	var wg sync.WaitGroup
	proxies := make([]*lifecycleProbe, 80)
	for i := range proxies {
		p := &lifecycleProbe{started: started, release: release}
		proxies[i] = p
		wg.Add(1)
		go func() { defer wg.Done(); runHealthProbe(ctx, p, "https://fixture.invalid/204", nil, time.Second) }()
	}
	for i := 0; i < healthProbeConcurrency; i++ {
		select {
		case <-started:
		case <-time.After(time.Second):
			t.Fatal("probe budget was not filled")
		}
	}
	select {
	case <-started:
		t.Error("providers exceeded the shared connection budget")
	case <-time.After(30 * time.Millisecond):
	}
	close(release)
	wg.Wait()
	for _, p := range proxies {
		if p.calls.Load() != 1 {
			t.Fatal("a queued node was skipped")
		}
	}
	runHealthProbe(ctx, proxies[0], "https://fixture.invalid/204", nil, time.Second)
	if proxies[0].calls.Load() != 2 {
		t.Fatal("manual retry reused a completed result")
	}
}

func TestHealthProbeCancellationReleasesQueuedWork(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	started := make(chan struct{}, 80)
	release := make(chan struct{})
	defer close(release)
	var wg sync.WaitGroup
	for i := 0; i < 80; i++ {
		p := &lifecycleProbe{started: started, release: release}
		wg.Add(1)
		go func() { defer wg.Done(); runHealthProbe(ctx, p, "https://fixture.invalid/204", nil, time.Second) }()
	}
	for i := 0; i < healthProbeConcurrency; i++ {
		<-started
	}
	cancel()
	wg.Wait()
	fresh := &lifecycleProbe{}
	runHealthProbe(context.Background(), fresh, "https://fixture.invalid/204", nil, time.Second)
	if fresh.calls.Load() != 1 {
		t.Fatal("cancelled work kept a new probe out")
	}
}

func TestHealthProbeIdentityIncludesURLStatusAndProxy(t *testing.T) {
	for _, kind := range []string{"url", "status", "proxy"} {
		t.Run(kind, func(t *testing.T) {
			started, release := make(chan struct{}, 2), make(chan struct{})
			defer close(release)
			p := &lifecycleProbe{started: started, release: release}
			ctx, cancel := context.WithCancel(context.Background())
			defer cancel()
			url := "https://fixture.invalid/204"
			var wg sync.WaitGroup
			wg.Add(2)
			go func() { defer wg.Done(); runHealthProbe(ctx, p, url, nil, time.Second) }()
			<-started
			secondURL, secondProxy := url, p
			var status utils.IntRanges[uint16]
			switch kind {
			case "url":
				secondURL += "/other"
			case "status":
				status, _ = utils.NewUnsignedRanges[uint16]("204")
			case "proxy":
				secondProxy = &lifecycleProbe{started: started, release: release}
			}
			go func() { defer wg.Done(); runHealthProbe(ctx, secondProxy, secondURL, status, time.Second) }()
			select {
			case <-started:
			case <-time.After(time.Second):
				t.Error(fmt.Sprintf("different %s incorrectly shared a probe", kind))
			}
			cancel()
			wg.Wait()
		})
	}
}
