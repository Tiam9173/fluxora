package provider

import (
	"context"
	"errors"
	"fmt"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/component/carrier"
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
	done      chan struct{}
	cancel    context.CancelFunc
	waiters   int
	queue     time.Duration
	probe     time.Duration
	noDelay   bool
	errorType string
	timedOut  bool
}

type healthProbeObservation struct {
	coalesced bool
	queue     time.Duration
	probe     time.Duration
	elapsed   time.Duration
	noDelay   bool
	errorType string
	timedOut  bool
	cancelled bool
}

var healthProbes = struct {
	sync.Mutex
	slots   chan struct{}
	flights map[healthProbeKey]*healthProbeFlight
}{slots: make(chan struct{}, healthProbeConcurrency), flights: make(map[healthProbeKey]*healthProbeFlight)}

func runHealthProbe(ctx context.Context, proxy C.Proxy, url string, status utils.IntRanges[uint16], timeout time.Duration) healthProbeObservation {
	started := time.Now()
	if ctx.Err() != nil {
		return healthProbeObservation{cancelled: true}
	}
	key := healthProbeKey{proxy: proxy, url: url, status: status.String(), timeout: timeout}
	healthProbes.Lock()
	flight := healthProbes.flights[key]
	coalesced := flight != nil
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
			queuedAt := time.Now()
			select {
			case healthProbes.slots <- struct{}{}:
				defer func() { <-healthProbes.slots }()
			case <-probeCtx.Done():
				return
			}
			if probeCtx.Err() != nil {
				return
			}
			flight.queue = time.Since(queuedAt)
			// Queueing for a slot does not consume the node's handshake budget.
			probeCtx, end := context.WithTimeout(probeCtx, timeout)
			defer end()
			probeStarted := time.Now()
			delay, err := proxy.URLTest(carrier.BackgroundCheck(probeCtx), url, status)
			flight.probe = time.Since(probeStarted)
			flight.noDelay = err == nil && (delay == 0 || delay == ^uint16(0))
			flight.timedOut = errors.Is(err, context.DeadlineExceeded)
			if err != nil {
				flight.errorType = fmt.Sprintf("%T", err)
			}
		}()
	}
	flight.waiters++
	healthProbes.Unlock()
	observation := healthProbeObservation{coalesced: coalesced}
	select {
	case <-ctx.Done():
		observation.cancelled = true
	case <-flight.done:
		// The closed channel publishes these fields; a cancelled waiter must
		// not read them while the shared probe is still running.
		observation.queue = flight.queue
		observation.probe = flight.probe
		observation.noDelay = flight.noDelay
		observation.errorType = flight.errorType
		observation.timedOut = flight.timedOut
	}
	observation.elapsed = time.Since(started)
	healthProbes.Lock()
	flight.waiters--
	if flight.waiters == 0 {
		flight.cancel()
		if healthProbes.flights[key] == flight {
			delete(healthProbes.flights, key)
		}
	}
	healthProbes.Unlock()
	return observation
}
