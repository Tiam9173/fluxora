package dns

import (
	"context"
	"errors"
	"fmt"
	"net"
	"os"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	icontext "github.com/metacubex/mihomo/context"
	D "github.com/miekg/dns"
)

func resetEvents(t *testing.T) {
	SetEventRecording(false)
	ClearQueryEvents()
	t.Cleanup(func() { SetEventRecording(false); ClearQueryEvents() })
}

func TestQueryEventsServiceRecordsRealRepliesOnlyWhileEnabled(t *testing.T) {
	resetEvents(t)
	service := &Service{handler: func(ctx *icontext.DNSContext, msg *D.Msg) (*D.Msg, error) {
		ctx.SetType(icontext.DNSTypeFakeIP)
		return new(D.Msg).SetReply(msg), nil
	}}
	request := new(D.Msg).SetQuestion("private.example.", D.TypeA)
	if _, err := service.ServeMsg(context.Background(), request); err != nil {
		t.Fatal(err)
	}
	if len(QueryEvents().Events) != 0 {
		t.Fatal("disabled recording stored an event")
	}
	SetEventRecording(true)
	if _, err := service.ServeMsg(context.Background(), request); err != nil {
		t.Fatal(err)
	}
	events := QueryEvents().Events
	if len(events) != 1 || events[0].Name != request.Question[0].Name || events[0].Mode != "fakeip" || events[0].CacheHit != nil || events[0].Rcode != 0 {
		t.Fatalf("unexpected service event: %+v", events)
	}
	SetEventRecording(false)
	_, _ = service.ServeMsg(context.Background(), request)
	if len(QueryEvents().Events) != 1 {
		t.Fatal("paused recording changed")
	}
	ClearQueryEvents()
	if len(QueryEvents().Events) != 0 {
		t.Fatal("clear retained history")
	}
}

func TestQueryEventsBoundedConcurrentAndRedacted(t *testing.T) {
	resetEvents(t)
	SetEventRecording(true)
	service := &Service{handler: func(ctx *icontext.DNSContext, msg *D.Msg) (*D.Msg, error) {
		ctx.SetType(icontext.DNSTypeRaw)
		return nil, errors.New("https://user:secret@upstream.example/private-token")
	}}
	var workers sync.WaitGroup
	for i := 0; i < 800; i++ {
		workers.Add(1)
		go func(i int) {
			defer workers.Done()
			_, _ = service.ServeMsg(context.Background(), new(D.Msg).SetQuestion(fmt.Sprintf("n%d.example.", i), D.TypeA))
		}(i)
	}
	workers.Wait()
	events := QueryEvents().Events
	if len(events) != eventCapacity {
		t.Fatalf("count=%d", len(events))
	}
	for i, event := range events {
		if event.Failure != "resolver_error" {
			t.Fatalf("raw error escaped: %+v", event)
		}
		if i > 0 && events[i-1].ID <= event.ID {
			t.Fatal("events are not newest first")
		}
	}
}

func TestQueryEventsClearRejectsInflightWithoutStoppingRecording(t *testing.T) {
	resetEvents(t)
	SetEventRecording(true)
	start, generation := beginQueryEvent()
	ClearQueryEvents()
	ctx := icontext.NewDNSContext(context.Background())
	question := D.Question{Name: "old.example.", Qtype: D.TypeA}
	finishQueryEvent(start, generation, ctx, question, nil, context.Canceled)
	if len(QueryEvents().Events) != 0 {
		t.Fatal("in-flight result repopulated cleared history")
	}
	if !QueryEvents().Enabled {
		t.Fatal("clear stopped recording")
	}
}

func TestQueryEventsContinueWithoutUIAndExpireOnlyData(t *testing.T) {
	t.Setenv("GODEBUG", os.Getenv("GODEBUG")+",asynctimerchan=0")
	synctest.Test(t, func(t *testing.T) {
		resetEvents(t)
		SetEventRecording(true)
		service := &Service{handler: func(_ *icontext.DNSContext, m *D.Msg) (*D.Msg, error) {
			return new(D.Msg).SetReply(m), nil
		}}
		time.Sleep(30 * time.Second)
		_, _ = service.ServeMsg(context.Background(), new(D.Msg).SetQuestion("background.example.", D.TypeA))
		if snapshot := QueryEvents(); !snapshot.Enabled || len(snapshot.Events) != 1 {
			t.Fatalf("recording needs a UI heartbeat: %+v", snapshot)
		}
		time.Sleep(eventRetention + time.Second)
		synctest.Wait()
		queryHistory.mu.Lock()
		count := queryHistory.count
		queryHistory.mu.Unlock()
		if count != 0 || !QueryEvents().Enabled {
			t.Fatal("retention must erase expired data without disabling recording")
		}
		_, _ = service.ServeMsg(context.Background(), new(D.Msg).SetQuestion("later.example.", D.TypeAAAA))
		if len(QueryEvents().Events) != 1 {
			t.Fatal("recording did not continue after retention cleanup")
		}
	})
}

func TestQueryEventsCoreSessionReset(t *testing.T) {
	resetEvents(t)
	SetEventRecording(true)
	start, generation := beginQueryEvent()
	ctx := icontext.NewDNSContext(context.Background())
	question := D.Question{Name: "session.example.", Qtype: D.TypeA}
	finishQueryEvent(start, generation, ctx, question, nil, context.Canceled)
	ResetQueryEvents()
	SetEventRecording(true)
	finishQueryEvent(start, generation, ctx, question, nil, context.Canceled)
	if len(QueryEvents().Events) != 0 {
		t.Fatal("old core session repopulated history")
	}
	ResetQueryEvents()
	if QueryEvents().Enabled || queryHistory.expiry != nil {
		t.Fatal("session reset retained recording or its cleanup timer")
	}
}

func TestQueryEventsReportObservedCacheHit(t *testing.T) {
	resetEvents(t)
	SetEventRecording(true)
	addr, calls := startTestDNS(t, nil)
	r := testResolver(addr, "lru")
	service := &Service{handler: withResolver(r, true)}
	for i := 0; i < 2; i++ {
		_, err := service.ServeMsg(context.Background(), new(D.Msg).SetQuestion("cache.example.", D.TypeA))
		if err != nil {
			t.Fatal(err)
		}
	}
	events := QueryEvents().Events
	if len(events) != 2 || events[0].CacheHit == nil || !*events[0].CacheHit || events[1].CacheHit == nil || *events[1].CacheHit || calls.Load() != 1 {
		t.Fatalf("unexpected cache observations: %+v", events)
	}
}

func TestQueryEventsSnapshotIsolationRetentionAndPause(t *testing.T) {
	resetEvents(t)
	SetEventRecording(true)
	ctx := icontext.NewDNSContext(context.Background())
	ctx.SetType(icontext.DNSTypeRaw)
	ctx.SetCacheHit(true)
	question := D.Question{Name: "observed.example.", Qtype: D.TypeA}
	reply := &D.Msg{Answer: []D.RR{&D.A{A: net.IPv4(192, 0, 2, 1)}}}
	start, generation := beginQueryEvent()
	finishQueryEvent(start, generation, ctx, question, reply, nil)
	snapshot := QueryEvents()
	snapshot.Events[0].Addresses[0] = "changed"
	*snapshot.Events[0].CacheHit = false
	if next := QueryEvents().Events[0]; next.Addresses[0] != "192.0.2.1" || !*next.CacheHit {
		t.Fatal("snapshot mutated the underlying history")
	}
	start, generation = beginQueryEvent()
	SetEventRecording(false)
	SetEventRecording(true)
	finishQueryEvent(start, generation, ctx, question, reply, nil)
	if len(QueryEvents().Events) != 1 {
		t.Fatal("paused in-flight event entered a new recording session")
	}
	queryHistory.mu.Lock()
	queryHistory.items[0].Time = time.Now().Add(-eventRetention - time.Second).UnixMilli()
	queryHistory.mu.Unlock()
	if len(QueryEvents().Events) != 0 {
		t.Fatal("expired event remained visible")
	}
}

func TestQueryEventsConcurrentControls(t *testing.T) {
	resetEvents(t)
	var workers sync.WaitGroup
	for i := 0; i < 4; i++ {
		workers.Add(1)
		go func() {
			defer workers.Done()
			ctx := icontext.NewDNSContext(context.Background())
			ctx.SetType(icontext.DNSTypeRaw)
			for j := 0; j < 100; j++ {
				SetEventRecording(true)
				start, generation := beginQueryEvent()
				finishQueryEvent(start, generation, ctx, D.Question{Name: "concurrent.example.", Qtype: D.TypeA}, nil, context.DeadlineExceeded)
				_ = QueryEvents()
				ClearQueryEvents()
				SetEventRecording(false)
			}
		}()
	}
	workers.Wait()
	SetEventRecording(false)
	ClearQueryEvents()
	if snapshot := QueryEvents(); snapshot.Enabled || len(snapshot.Events) != 0 {
		t.Fatal("final stop/clear did not take effect")
	}
}

func BenchmarkQueryEventCapture(b *testing.B) {
	for _, enabled := range []bool{false, true} {
		b.Run(fmt.Sprintf("enabled=%v", enabled), func(b *testing.B) {
			SetEventRecording(enabled)
			b.Cleanup(func() { SetEventRecording(false); ClearQueryEvents() })
			ctx := icontext.NewDNSContext(context.Background())
			ctx.SetType(icontext.DNSTypeRaw)
			question := D.Question{Name: "benchmark.example.", Qtype: D.TypeA}
			reply := &D.Msg{MsgHdr: D.MsgHdr{Rcode: D.RcodeSuccess}}
			b.ReportAllocs()
			b.ResetTimer()
			for i := 0; i < b.N; i++ {
				start, generation := beginQueryEvent()
				finishQueryEvent(start, generation, ctx, question, reply, nil)
			}
		})
	}
}
