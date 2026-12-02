package dns

import (
	"context"
	"errors"
	"sync"
	"sync/atomic"
	"time"

	icontext "github.com/metacubex/mihomo/context"
	D "github.com/miekg/dns"
)

const eventCapacity = 300
const eventLease = 15 * time.Second
const eventRetention = 10 * time.Minute

// QueryEvent describes a completed request handled by the DNS service, including
// hosts and Fake-IP replies. Active controller lookups do not enter this path.
// Raw errors and upstream URLs are deliberately excluded from the history.
type QueryEvent struct {
	ID         uint64   `json:"id"`
	Time       int64    `json:"time"`
	Name       string   `json:"name"`
	Type       uint16   `json:"type"`
	Mode       string   `json:"mode"`
	CacheHit   *bool    `json:"cacheHit"`
	DurationMS float64  `json:"durationMs"`
	Rcode      int      `json:"rcode"`
	Answers    int      `json:"answers"`
	Addresses  []string `json:"addresses"`
	Failure    string   `json:"failure,omitempty"`
}

type EventSnapshot struct {
	Enabled  bool         `json:"enabled"`
	Capacity int          `json:"capacity"`
	Events   []QueryEvent `json:"events"`
}

type eventHistory struct {
	until      atomic.Int64
	mu         sync.Mutex
	generation uint64
	sequence   uint64
	next       int
	count      int
	items      [eventCapacity]QueryEvent
	expiry     *time.Timer
}

var queryHistory eventHistory

// Recording is opt-in and leased: a disconnected/closed UI cannot leave an
// unbounded collector running. Nothing is persisted or sent outside the core.
func SetEventRecording(enabled bool) {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	if enabled {
		if queryHistory.until.Load() <= time.Now().UnixNano() {
			queryHistory.generation++
		}
		queryHistory.until.Store(time.Now().Add(eventLease).UnixNano())
		if queryHistory.expiry != nil {
			queryHistory.expiry.Stop()
		}
		queryHistory.expiry = time.AfterFunc(eventRetention+eventLease, func() {
			queryHistory.mu.Lock()
			defer queryHistory.mu.Unlock()
			if queryHistory.until.Load()+int64(eventRetention) <= time.Now().UnixNano() {
				queryHistory.items = [eventCapacity]QueryEvent{}
				queryHistory.next, queryHistory.count = 0, 0
			}
		})
	} else {
		queryHistory.until.Store(0)
		queryHistory.generation++
	}
}

func ClearQueryEvents() {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	queryHistory.generation++
	queryHistory.items = [eventCapacity]QueryEvent{}
	queryHistory.next, queryHistory.count = 0, 0
}

func QueryEvents() EventSnapshot {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	now := time.Now()
	snapshot := EventSnapshot{
		Enabled:  queryHistory.until.Load() > now.UnixNano(),
		Capacity: eventCapacity, Events: make([]QueryEvent, 0, queryHistory.count),
	}
	for i := 0; i < queryHistory.count; i++ {
		index := (queryHistory.next - 1 - i + eventCapacity) % eventCapacity
		event := queryHistory.items[index]
		if event.Time < now.Add(-eventRetention).UnixMilli() {
			queryHistory.items[index] = QueryEvent{}
			continue
		}
		// Callers receive copies and cannot mutate the ring through slices/pointers.
		event.Addresses = append([]string{}, event.Addresses...)
		if event.CacheHit != nil {
			hit := *event.CacheHit
			event.CacheHit = &hit
		}
		snapshot.Events = append(snapshot.Events, event)
	}
	return snapshot
}

func beginQueryEvent() (time.Time, uint64) {
	until := queryHistory.until.Load()
	if until == 0 {
		return time.Time{}, 0
	}
	now := time.Now()
	if until <= now.UnixNano() {
		queryHistory.until.CompareAndSwap(until, 0)
		return time.Time{}, 0
	}
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	if queryHistory.until.Load() <= now.UnixNano() {
		return time.Time{}, 0
	}
	return now, queryHistory.generation
}

func finishQueryEvent(start time.Time, generation uint64, ctx *icontext.DNSContext, question D.Question, reply *D.Msg, err error) {
	if start.IsZero() {
		return
	}
	event := QueryEvent{
		Time: start.UnixMilli(), Name: question.Name, Type: question.Qtype,
		Mode: ctx.Type(), CacheHit: ctx.CacheHit(),
		DurationMS: float64(time.Since(start)) / float64(time.Millisecond),
		Addresses:  []string{}, Rcode: D.RcodeServerFailure,
	}
	if len(event.Name) > 255 {
		return
	}
	if reply != nil {
		event.Rcode, event.Answers = reply.Rcode, len(reply.Answer)
		for _, record := range reply.Answer {
			if len(event.Addresses) == 8 {
				break
			}
			switch value := record.(type) {
			case *D.A:
				event.Addresses = append(event.Addresses, value.A.String())
			case *D.AAAA:
				event.Addresses = append(event.Addresses, value.AAAA.String())
			}
		}
	}
	if err != nil {
		event.Failure = "resolver_error"
		if errors.Is(err, context.DeadlineExceeded) {
			event.Failure = "timeout"
		} else if errors.Is(err, context.Canceled) {
			event.Failure = "cancelled"
		}
	}
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	if generation != queryHistory.generation || queryHistory.until.Load() <= time.Now().UnixNano() {
		return
	}
	queryHistory.sequence++
	event.ID = queryHistory.sequence
	queryHistory.items[queryHistory.next] = event
	queryHistory.next = (queryHistory.next + 1) % eventCapacity
	if queryHistory.count < eventCapacity {
		queryHistory.count++
	}
}
