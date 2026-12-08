package provider

import (
	"context"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	C "github.com/metacubex/mihomo/constant"
)

// Shared in-flight probes and a global limit avoid multiplying connections when
// providers/groups reuse nodes. Like Bettbox's health checks, identity includes
// the proxy instance, URL and status policy; completed results are not cached.
const healthProbeConcurrency = 32

type healthProbeKey struct {
	proxy       C.Proxy
	url, status string
	timeout     time.Duration
}

type healthProbeFlight struct {
	done    chan struct{}
	cancel  context.CancelFunc
	waiters int
}

var healthProbes = struct {
	sync.Mutex
	slots   chan struct{}
	flights map[healthProbeKey]*healthProbeFlight
}{slots: make(chan struct{}, healthProbeConcurrency), flights: make(map[healthProbeKey]*healthProbeFlight)}

func runHealthProbe(ctx context.Context, proxy C.Proxy, url string, status utils.IntRanges[uint16], timeout time.Duration) {
	if ctx.Err() != nil {
		return
	}
	key := healthProbeKey{proxy: proxy, url: url, status: status.String(), timeout: timeout}
	healthProbes.Lock()
	flight := healthProbes.flights[key]
	if flight == nil {
		probeCtx, cancel := context.WithCancel(context.Background())
		flight = &healthProbeFlight{done: make(chan struct{}), cancel: cancel}
		healthProbes.flights[key] = flight
		go func() {
			defer func() {
				cancel()
				healthProbes.Lock()
				if healthProbes.flights[key] == flight {
					delete(healthProbes.flights, key)
				}
				close(flight.done)
				healthProbes.Unlock()
			}()
			select {
			case healthProbes.slots <- struct{}{}:
				defer func() { <-healthProbes.slots }()
			case <-probeCtx.Done():
				return
			}
			if probeCtx.Err() != nil {
				return
			}
			// Queueing for a slot does not consume the node's handshake budget.
			probeCtx, end := context.WithTimeout(probeCtx, timeout)
			defer end()
			_, _ = proxy.URLTest(probeCtx, url, status)
		}()
	}
	flight.waiters++
	healthProbes.Unlock()
	select {
	case <-ctx.Done():
	case <-flight.done:
	}
	healthProbes.Lock()
	flight.waiters--
	if flight.waiters == 0 {
		flight.cancel()
		if healthProbes.flights[key] == flight {
			delete(healthProbes.flights, key)
		}
	}
	healthProbes.Unlock()
}
