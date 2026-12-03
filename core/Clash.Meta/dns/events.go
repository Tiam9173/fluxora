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
	enabled          atomic.Bool
	mu               sync.Mutex
	generation       uint64
	sequence         uint64
	next             int
	count            int
	items            [eventCapacity]QueryEvent
	expiry           *time.Timer
	expiryGeneration uint64
}

var queryHistory eventHistory

// Recording is an explicit, core-session choice. UI visibility only controls
// polling; the ring and retention bound memory even when no UI is connected.
func SetEventRecording(enabled bool) {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	if queryHistory.enabled.Swap(enabled) != enabled {
		queryHistory.generation++
	}
}

func ClearQueryEvents() {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	queryHistory.clearLocked()
}

// ResetQueryEvents ends a core session, including Android's in-process core.
func ResetQueryEvents() {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	queryHistory.enabled.Store(false)
	queryHistory.clearLocked()
}

func (h *eventHistory) clearLocked() {
	h.expiryGeneration++
	if h.expiry != nil {
		h.expiry.Stop()
		h.expiry = nil
	}
	h.generation++
	h.items = [eventCapacity]QueryEvent{}
	h.next, h.count = 0, 0
}

// At most one idle timer is retained, and only while there are records to erase.
func (h *eventHistory) scheduleExpiryLocked(delay time.Duration) {
	h.expiryGeneration++
	generation := h.expiryGeneration
	h.expiry = time.AfterFunc(delay, func() {
		h.mu.Lock()
		defer h.mu.Unlock()
		if generation != h.expiryGeneration {
			return
		}
		h.expiry = nil
		now := time.Now()
		var retained [eventCapacity]QueryEvent
		count := 0
		var oldest int64
		for i := h.count; i > 0; i-- {
			event := h.items[(h.next-i+eventCapacity)%eventCapacity]
			if event.ID == 0 || event.Time <= now.Add(-eventRetention).UnixMilli() {
				continue
			}
			retained[count] = event
			count++
			if oldest == 0 || event.Time < oldest {
				oldest = event.Time
			}
		}
		h.items, h.count, h.next = retained, count, count%eventCapacity
		if count > 0 {
			h.scheduleExpiryLocked(time.Until(time.UnixMilli(oldest).Add(eventRetention)) + time.Millisecond)
		}
	})
}

func QueryEvents() EventSnapshot {
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	now := time.Now()
	snapshot := EventSnapshot{
		Enabled:  queryHistory.enabled.Load(),
		Capacity: eventCapacity, Events: make([]QueryEvent, 0, queryHistory.count),
	}
	for i := 0; i < queryHistory.count; i++ {
		index := (queryHistory.next - 1 - i + eventCapacity) % eventCapacity
		event := queryHistory.items[index]
		if event.ID == 0 || event.Time <= now.Add(-eventRetention).UnixMilli() {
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
	if !queryHistory.enabled.Load() {
		return time.Time{}, 0
	}
	queryHistory.mu.Lock()
	defer queryHistory.mu.Unlock()
	if !queryHistory.enabled.Load() {
		return time.Time{}, 0
	}
	return time.Now(), queryHistory.generation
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
	if generation != queryHistory.generation || !queryHistory.enabled.Load() {
		return
	}
	queryHistory.sequence++
	event.ID = queryHistory.sequence
	queryHistory.items[queryHistory.next] = event
	queryHistory.next = (queryHistory.next + 1) % eventCapacity
	if queryHistory.count < eventCapacity {
		queryHistory.count++
	}
	if queryHistory.expiry == nil {
		queryHistory.scheduleExpiryLocked(eventRetention)
	}
}
