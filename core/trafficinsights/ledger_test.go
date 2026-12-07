package trafficinsights

import (
	"encoding/json"
	"fmt"
	"testing"
	"time"
)

func TestEpochReplayAndConnectionRollback(t *testing.T) {
	now := at("2026-12-07T12:00:00Z")
	l := New(now)
	l.Observe(Sample{Epoch: "old", Seq: 1, At: now})
	l.Observe(Sample{Epoch: "new", Seq: 1, At: now.Add(time.Second)})
	l.Observe(Sample{Epoch: "old", Seq: 999, At: now.Add(time.Second * 2), Bytes: Bytes{999, 999}})
	l.Observe(Sample{Epoch: "new", Seq: 2, At: now.Add(time.Second * 3), Bytes: Bytes{10, 20}})
	if l.Global.Total != (Bytes{10, 20}) {
		t.Fatal(l.Global.Total)
	}
	l.SetApps(true, now)
	c := Connection{ID: "c", Started: now, At: now.Add(time.Second), Bytes: Bytes{100, 100}}
	l.ObserveConnection(c)
	c.At = c.At.Add(time.Second)
	c.Bytes = Bytes{50, 150}
	l.ObserveConnection(c)
	c.At = c.At.Add(time.Second)
	c.Bytes = Bytes{200, 200}
	l.ObserveConnection(c)
	if l.Apps[Unknown].History.Total != (Bytes{200, 200}) {
		t.Fatal("re-added rollback bytes")
	}
}

func TestAppIdentityChangeClearAndSessionReset(t *testing.T) {
	now := at("2026-12-07T12:00:00Z")
	l := New(now)
	l.SetApps(true, now)
	c := Connection{ID: "c", Started: now, At: now.Add(time.Second), Bytes: Bytes{100, 100}}
	l.ObserveConnection(c)
	c.Identity = Identity{Key: "app", Name: "Application", Status: "process"}
	c.At = c.At.Add(time.Second)
	c.Bytes = Bytes{150, 200}
	l.ObserveConnection(c)
	if l.Apps[Unknown].History.Total != (Bytes{100, 100}) || l.Apps["app"].History.Total != (Bytes{50, 100}) {
		t.Fatal("identity migration duplicated")
	}
	l.ResetSession(c.At)
	l.ClearApps("app", c.At)
	c.At = c.At.Add(time.Second)
	c.Bytes = Bytes{180, 240}
	l.ObserveConnection(c)
	if l.Apps["app"].History.Total != (Bytes{30, 40}) || l.Apps["app"].Session != (Bytes{30, 40}) {
		t.Fatal("clear/reset replayed bytes")
	}
	l.SetApps(false, c.At)
	c.At = c.At.Add(time.Second)
	c.Bytes = Bytes{500, 500}
	l.ObserveConnection(c)
	l.SetApps(true, c.At)
	l.ObserveConnection(c)
	c.At = c.At.Add(time.Second)
	c.Bytes = Bytes{510, 520}
	l.ObserveConnection(c)
	if l.Apps["app"].History.Total != (Bytes{40, 60}) {
		t.Fatal("disabled interval backfilled")
	}
}

func TestDSTAndHourBoundary(t *testing.T) {
	for _, pair := range [][2]string{
		{"2026-03-08T01:59:55-05:00", "2026-03-08T03:00:00-04:00"},
		{"2026-11-01T01:59:55-04:00", "2026-11-01T01:00:00-05:00"},
		{"2024-02-29T23:59:55Z", "2024-03-01T00:00:00Z"},
		{"2026-12-06T23:59:55Z", "2026-12-07T00:00:00Z"},
	} {
		l := New(at(pair[0]))
		l.Observe(sample(1, pair[0], 0, 0))
		l.Observe(sample(2, pair[1], 15, 25))
		if l.Global.Unassigned != (Bytes{15, 25}) || l.Global.Total != (Bytes{15, 25}) {
			t.Fatal(pair, l.Global)
		}
	}
	l := New(at("2026-12-07T12:59:55Z"))
	l.Observe(sample(1, "2026-12-07T12:59:55Z", 0, 0))
	l.Observe(sample(2, "2026-12-07T13:00:00Z", 10, 20))
	if l.Global.Days["2026-12-07"].Bytes != (Bytes{10, 20}) || len(l.Global.Hours) != 0 || !l.Global.Partial {
		t.Fatal("hour gap concealed")
	}
}

func TestRetentionCapacityAndPrivacy(t *testing.T) {
	now := at("2026-12-07T12:00:00Z")
	l := New(now)
	l.SetApps(true, now)
	for i := 0; i < 10000; i++ {
		l.ObserveConnection(Connection{ID: fmt.Sprint(i), Started: now, At: now.Add(time.Second), Bytes: Bytes{10, 20}, Identity: Identity{Key: fmt.Sprint(i), Name: "Test", Status: "process"}, Terminal: true})
	}
	if len(l.Apps) > MaxApps || len(l.connections) > MaxConnections || !l.AppsPartial {
		t.Fatal("unbounded")
	}
	l.Prune(now.Add(11 * time.Minute))
	if len(l.connections) != 0 {
		t.Fatal("closed cursors leaked")
	}
	old := now.AddDate(-2, 0, 0)
	l.Global.record(Bytes{99, 20}, old, old.Add(time.Second))
	total := l.Global.Total
	l.Prune(now)
	if len(l.Global.Days) != 0 || l.Global.Total != total {
		t.Fatal("retention destroyed all-time total")
	}
	data, err := json.Marshal(l)
	if err != nil || len(data) > MaxStoreBytes {
		t.Fatal(len(data), err)
	}
	t.Logf("10K connection churn: apps=%d checkpoint=%d bytes", len(l.Apps), len(data))
}

func TestAndroidIdentityAdapter(t *testing.T) {
	for _, raw := range []string{"legacy.package", `{"process":"legacy.package"}`, `{"process":"legacy.package","key":"42:app@1","name":"app","status":"unverified"}`} {
		name, id := AndroidIdentity(raw)
		if name != "legacy.package" || id.Key != "" {
			t.Fatal(name, id)
		}
	}
	name, id := AndroidIdentity(`{"process":"route.package","key":"10001:a@1|b@2","name":"UID 10001 (2)","status":"shared"}`)
	if name != "route.package" || id.Status != "shared" || len(id.Key) != 64 {
		t.Fatal(name, id)
	}
}

func BenchmarkLedgerGlobal(b *testing.B) {
	now := time.Now()
	l := New(now)
	l.Observe(Sample{Epoch: "e", Seq: 1, At: now})
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		l.Observe(Sample{Epoch: "e", Seq: uint64(i + 2), At: now.Add(time.Duration(i+1) * time.Second), Bytes: Bytes{int64(i+1) * 100, int64(i+1) * 200}})
	}
}
func BenchmarkLedgerApp1000(b *testing.B) {
	now := time.Now()
	l := New(now)
	l.SetApps(true, now)
	connections := make([]Connection, 1000)
	for i := range connections {
		connections[i] = Connection{ID: fmt.Sprint(i), Started: now, Identity: Identity{Key: "test", Name: "Test", Status: "process"}}
	}
	b.ReportAllocs()
	b.ResetTimer()
	for n := 0; n < b.N; n++ {
		for i := range connections {
			c := &connections[i]
			c.At = now.Add(time.Duration(n+1) * time.Second)
			c.Bytes = Bytes{int64(n+1) * 100, int64(n+1) * 200}
			l.ObserveConnection(*c)
		}
	}
}

func at(s string) time.Time {
	t, err := time.Parse(time.RFC3339, s)
	if err != nil {
		panic(err)
	}
	return t
}
func sample(seq uint64, when string, up, down int64) Sample {
	return Sample{Epoch: "core-a", Seq: seq, At: at(when), Bytes: Bytes{Up: up, Down: down}}
}

func TestCounterDeltasAndReset(t *testing.T) {
	l := New(at("2026-12-07T12:00:00+08:00"))
	l.Observe(sample(1, "2026-12-07T12:00:00+08:00", 1000, 0))
	l.Observe(sample(2, "2026-12-07T12:00:05+08:00", 1500, 200))
	l.Observe(sample(2, "2026-12-07T12:00:05+08:00", 1500, 200))
	l.Observe(sample(1, "2026-12-07T12:00:00+08:00", 1000, 0))
	if l.Global.Total != (Bytes{500, 200}) {
		t.Fatal(l.Global.Total)
	}
	l.ResetSession(at("2026-12-07T12:00:05+08:00"))
	if l.Session != (Bytes{}) || l.Global.Total.Up != 500 {
		t.Fatal("reset erased history")
	}
	l.Observe(sample(3, "2026-12-07T12:00:10+08:00", 20, 0))
	l.Observe(sample(4, "2026-12-07T12:00:15+08:00", 70, 10))
	if l.Global.Total != (Bytes{550, 210}) {
		t.Fatal(l.Global.Total)
	}
	if l.Session != (Bytes{50, 10}) {
		t.Fatal(l.Session)
	}
}

func TestUnassignedConservation(t *testing.T) {
	for _, end := range []string{"2027-01-01T00:01:00+08:00", "2026-12-31T23:59:59+09:00", "2026-12-31T23:58:00+08:00"} {
		l := New(at("2026-12-31T23:59:00+08:00"))
		l.Observe(sample(1, "2026-12-31T23:59:00+08:00", 0, 0))
		l.Observe(sample(2, end, 100, 200))
		if l.Global.Unassigned != (Bytes{100, 200}) || l.Global.Total != l.Global.Unassigned {
			t.Fatal(end, l.Global)
		}
	}
}

func TestAppOptInAndFinalBytes(t *testing.T) {
	l := New(at("2026-12-07T12:00:00Z"))
	c := Connection{ID: "a", At: at("2026-12-07T12:00:05Z"), Started: at("2026-12-07T12:00:01Z"), Bytes: Bytes{100, 0}, Identity: Identity{Key: "browser", Name: "Browser", Status: "process"}}
	l.ObserveConnection(c)
	if len(l.Apps) != 0 {
		t.Fatal("not opted in")
	}
	l.SetApps(true, at("2026-12-07T12:00:00Z"))
	l.ObserveConnection(c)
	c.Bytes.Up = 170
	c.At = c.At.Add(time.Second)
	l.ObserveConnection(c)
	l.ObserveConnection(c)
	c.Bytes.Up = 200
	c.At = c.At.Add(time.Second)
	c.Terminal = true
	l.ObserveConnection(c)
	l.ObserveConnection(c)
	if l.Apps["browser"].History.Total.Up != 200 {
		t.Fatal(l.Apps)
	}
	l.SetApps(false, c.At)
	c.ID = "b"
	l.ObserveConnection(c)
	if l.Apps["browser"].History.Total.Up != 200 {
		t.Fatal("recorded while disabled")
	}
}

func TestOldConnectionDoesNotBackfill(t *testing.T) {
	now := at("2026-12-07T12:00:00Z")
	l := New(now)
	l.SetApps(true, now)
	c := Connection{ID: "old", Started: now.Add(-time.Hour), At: now, Bytes: Bytes{1000, 0}}
	l.ObserveConnection(c)
	c.At = now.Add(time.Second)
	c.Bytes.Up = 1300
	l.ObserveConnection(c)
	if l.Apps[Unknown].History.Total.Up != 300 {
		t.Fatal("backfilled", l.Apps)
	}
}

func TestShortConnectionEpochReuseAndCalendar(t *testing.T) {
	now := at("2026-12-31T23:59:55+08:00")
	l := New(now)
	l.SetApps(true, now)
	l.Observe(Sample{Epoch: "old", Seq: 1, At: now})
	c := Connection{ID: "reused", Started: now, At: now.Add(time.Second), Bytes: Bytes{100, 200}, Terminal: true}
	// The connection completed entirely between collector ticks.
	l.ObserveConnection(c)
	l.ObserveConnection(c)
	l.Observe(Sample{Epoch: "new", Seq: 1, At: now.Add(2 * time.Second)})
	c.Started, c.At = now.Add(2*time.Second), now.Add(10*time.Second)
	c.Bytes = Bytes{40, 60}
	c.Identity = Identity{Key: "new-app", Name: "New", Status: "process"}
	l.ObserveConnection(c)
	if l.Apps[Unknown].History.Total != (Bytes{100, 200}) || l.Apps["new-app"].History.Total != (Bytes{40, 60}) {
		t.Fatal("connection reuse lost or mixed bytes")
	}
	if l.Apps["new-app"].History.Unassigned != c.Bytes || len(l.Apps["new-app"].History.Days) != 0 {
		t.Fatal("cross-year connection falsely assigned to a date")
	}
}
