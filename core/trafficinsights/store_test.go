package trafficinsights

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestEmptyCheckpointPreservesHourlyArchive(t *testing.T) {
	dir := t.TempDir()
	now := at("2026-12-07T12:00:00Z")
	s, l, err := Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	l = l.Clone() // A management command before the first traffic sample.
	if l.Global.Hours == nil {
		t.Fatal("empty hourly archive lost during transaction clone")
	}
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	s.Close()
	s, l, err = Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	if l.Warning != "" || l.Global.Hours == nil {
		t.Fatal("valid empty history treated as corrupt")
	}
	l.Observe(sample(1, "2026-12-07T12:00:00Z", 0, 0))
	l.Observe(sample(2, "2026-12-07T12:00:05Z", 100, 200))
	if len(l.Global.Hours) != 1 {
		t.Fatal("hourly archive did not resume")
	}
}

func TestInvalidPrimaryCannotOverwriteFutureBackup(t *testing.T) {
	dir := t.TempDir()
	primary := filepath.Join(dir, "history.json")
	backup := filepath.Join(dir, "history.bak.json")
	os.WriteFile(primary, []byte("{"), 0600)
	os.WriteFile(backup, []byte(`{"version":99}`), 0600)
	s, _, err := Open(dir, time.Now())
	if s != nil {
		s.Close()
	}
	if !errors.Is(err, errVersion) {
		t.Fatal("future backup accepted", err)
	}
	data, _ := os.ReadFile(backup)
	if string(data) != `{"version":99}` {
		t.Fatal("future backup changed")
	}
}

func TestUnrecoverableHistoryIsPreserved(t *testing.T) {
	dir := t.TempDir()
	for _, name := range []string{"history.json", "history.bak.json"} {
		os.WriteFile(filepath.Join(dir, name), []byte("damaged"), 0600)
	}
	s, _, err := Open(dir, time.Now())
	if s != nil {
		s.Close()
	}
	if err == nil {
		t.Fatal("unrecoverable history silently replaced")
	}
	for _, name := range []string{"history.json", "history.bak.json"} {
		data, _ := os.ReadFile(filepath.Join(dir, name))
		if string(data) != "damaged" {
			t.Fatal("damaged checkpoint overwritten")
		}
	}
}

func TestStoreWriteFailureLeavesPreviousCheckpoint(t *testing.T) {
	dir := t.TempDir()
	s, l, err := Open(dir, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	before, _ := os.ReadFile(filepath.Join(dir, "history.json"))
	blocked := filepath.Join(dir, "blocked")
	if err = os.WriteFile(blocked, []byte("file"), 0600); err != nil {
		t.Fatal(err)
	}
	s.dir = blocked
	if err = s.Save(l); err == nil {
		t.Fatal("write failure not surfaced")
	}
	after, _ := os.ReadFile(filepath.Join(dir, "history.json"))
	if string(before) != string(after) {
		t.Fatal("old checkpoint changed")
	}
}

func largeHistory(now time.Time) *Ledger {
	l := New(now)
	l.SetApps(true, now)
	for i := 0; i < 40; i++ {
		a := &App{Identity: Identity{Key: fmt.Sprint(i), Name: "Test", Status: "process"}, History: newHistory(false), Since: now.AddDate(0, 0, -300)}
		for day := 0; day < 300; day++ {
			from := now.AddDate(0, 0, -day)
			a.History.record(Bytes{100, 200}, from, from.Add(time.Second))
		}
		l.Apps[a.Key] = a
	}
	l.Prune(now)
	return l
}
func TestTenThousandAppBucketsBounded(t *testing.T) {
	l := largeHistory(time.Now())
	count := 0
	for _, a := range l.Apps {
		count += len(a.History.Days)
		if a.History.Total != (Bytes{30000, 60000}) {
			t.Fatal("all-time lost")
		}
	}
	if count != MaxAppDays || !l.AppsPartial {
		t.Fatal(count)
	}
	s, _, err := Open(t.TempDir(), time.Now())
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	file, _ := os.Stat(filepath.Join(s.dir, "history.json"))
	t.Logf("10K app days: %d bytes", file.Size())
}
func BenchmarkStore10KDays(b *testing.B) {
	l := largeHistory(time.Now())
	s, _, err := Open(b.TempDir(), time.Now())
	if err != nil {
		b.Fatal(err)
	}
	defer s.Close()
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		if err = s.Save(l); err != nil {
			b.Fatal(err)
		}
	}
}

func TestStoreRestartLockAndRecovery(t *testing.T) {
	dir := t.TempDir()
	now := at("2026-12-07T12:00:00Z")
	s, l, err := Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	if other, _, err := Open(dir, now); err == nil {
		other.Close()
		t.Fatal("second writer acquired")
	}
	l.Observe(sample(1, "2026-12-07T12:00:00Z", 0, 0))
	l.Observe(sample(2, "2026-12-07T12:00:05Z", 500, 600))
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	s.Close()
	s, l, err = Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	l.Observe(Sample{Epoch: "new", Seq: 1, At: now, Bytes: Bytes{900, 900}})
	l.Observe(Sample{Epoch: "new", Seq: 2, At: now.Add(time.Second), Bytes: Bytes{950, 990}})
	if l.Global.Total != (Bytes{550, 690}) {
		t.Fatal(l.Global.Total)
	}
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	s.Close()
	if err = os.WriteFile(filepath.Join(dir, "history.json"), []byte("{"), 0600); err != nil {
		t.Fatal(err)
	}
	s, l, err = Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	if l.Warning != "recovered_checkpoint" || l.Global.Total.Up != 550 {
		t.Fatal(l)
	}
}
func TestFutureSchemaNotOverwritten(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "history.json")
	os.WriteFile(path, []byte(`{"version":99}`), 0600)
	_, _, err := Open(dir, time.Now())
	if err == nil {
		t.Fatal("accepted future version")
	}
	data, _ := os.ReadFile(path)
	if string(data) != `{"version":99}` {
		t.Fatal("overwritten")
	}
}
func TestClearAppHistoryDoesNotResurrectFromBackup(t *testing.T) {
	dir := t.TempDir()
	now := time.Now()
	s, l, err := Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	l.SetApps(true, now)
	l.ObserveConnection(Connection{ID: "x", Started: now, At: now.Add(time.Second), Bytes: Bytes{100, 0}})
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	l.ClearApps("", now)
	if err = s.Save(l); err != nil {
		t.Fatal(err)
	}
	s.Close()
	os.WriteFile(filepath.Join(dir, "history.json"), []byte("bad"), 0600)
	s, l, err = Open(dir, now)
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	if len(l.Apps) != 0 {
		t.Fatal("resurrected app data")
	}
}
