package main

import (
	"core/trafficinsights"
	"encoding/json"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/atomic"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

type insightTracker struct {
	C.Connection
	info *statistic.TrackerInfo
}

func TestTrafficDeviceCalendarForUTCTrackers(t *testing.T) {
	zone := time.FixedZone("device", 8*3600)
	start := time.Date(2026, 12, 6, 23, 59, 59, 0, time.UTC)
	c := connectionCalendar(trafficinsights.Connection{
		ID: "calendar", Started: start, At: start.Add(2 * time.Second),
		Bytes: trafficinsights.Bytes{Up: 100, Down: 200},
	}, zone)
	l := trafficinsights.New(start.In(zone))
	l.SetApps(true, start.In(zone))
	l.ObserveConnection(c)
	if got := l.Apps[trafficinsights.Unknown].History.Days["2026-12-07"]; got == nil || got.Up != 100 || got.Down != 200 {
		t.Fatal("UTC tracker was not archived in the device calendar")
	}
}

func (t insightTracker) ID() string                   { return "fixture" }
func (t insightTracker) Close() error                 { return nil }
func (t insightTracker) Info() *statistic.TrackerInfo { return t.info }

func TestTrafficIdentityAndInternalScope(t *testing.T) {
	path := filepath.Join(t.TempDir(), "fixture.exe")
	i := &statistic.TrackerInfo{Metadata: &C.Metadata{ProcessPath: path, Uid: 42}, Counted: true, Start: time.Now(), UploadTotal: atomic.NewInt64(200), DownloadTotal: atomic.NewInt64(300)}
	c, ok := trafficConnection(insightTracker{info: i}, true)
	if !ok || c.Bytes != (trafficinsights.Bytes{Up: 200, Down: 300}) {
		t.Fatal(c, ok)
	}
	if runtime.GOOS != "android" {
		if c.Identity.Key == "" || c.Identity.Name != "fixture.exe" {
			t.Fatal(c.Identity)
		}
		data, _ := json.Marshal(c.Identity)
		if strings.Contains(string(data), filepath.Dir(path)) {
			t.Fatal("persisted path")
		}
		i.Metadata.Uid = 43
		other, _ := trafficConnection(insightTracker{info: i}, true)
		if other.Identity.Key == c.Identity.Key {
			t.Fatal("mixed users")
		}
		i.Metadata.Uid = 42
		i.Metadata.ProcessPath = filepath.Join(filepath.Dir(path), "different.exe")
		other, _ = trafficConnection(insightTracker{info: i}, true)
		if other.Identity.Key == c.Identity.Key {
			t.Fatal("different process paths mixed")
		}
	}
	i.Counted = false
	if _, ok = trafficConnection(insightTracker{info: i}, true); ok {
		t.Fatal("internal traffic counted")
	}
	i.Counted = true
	i.Metadata.ProcessPath = ""
	c, _ = trafficConnection(insightTracker{info: i}, true)
	if c.Identity.Key != "" {
		t.Fatal("guessed identity")
	}
}

func TestTrafficOwnerCommandsAndReset(t *testing.T) {
	initTrafficHistory(t.TempDir())
	defer stopTrafficHistory()
	first := trafficHistory.ledger
	initTrafficHistory(t.TempDir())
	if first != trafficHistory.ledger {
		t.Fatal("duplicate owner")
	}
	statistic.DefaultManager.PushUploaded(false, 100)
	handleTrafficInsights(`{"action":"apps","enabled":true}`)
	statistic.DefaultManager.PushDownloaded(false, 250)
	var response struct {
		Ledger *trafficinsights.Ledger `json:"ledger"`
		Error  string                  `json:"error"`
	}
	if err := json.Unmarshal([]byte(handleTrafficInsights("")), &response); err != nil {
		t.Fatal(err)
	}
	total := response.Ledger.Global.Total
	if total.Up < 100 || total.Down < 250 {
		t.Fatal(total)
	}
	handleTrafficInsights(`{"action":"resetSession"}`)
	json.Unmarshal([]byte(handleTrafficInsights("")), &response)
	if response.Ledger.Session != (trafficinsights.Bytes{}) || response.Ledger.Global.Total != total {
		t.Fatal("session reset erased history")
	}
	trafficCounterReset()
	json.Unmarshal([]byte(handleTrafficInsights("")), &response)
	if response.Ledger.Global.Total != total {
		t.Fatal("core reset erased history")
	}
	handleTrafficInsights(`{"action":"clearGlobal"}`)
	json.Unmarshal([]byte(handleTrafficInsights("")), &response)
	if response.Ledger.Global.Total != (trafficinsights.Bytes{}) {
		t.Fatal("clear failed")
	}
}

func TestTrafficConcurrentReadersAndClosedCallback(t *testing.T) {
	initTrafficHistory(t.TempDir())
	defer stopTrafficHistory()
	handleTrafficInsights(`{"action":"apps","enabled":true}`)
	tracker := insightTracker{info: &statistic.TrackerInfo{Counted: true, Start: time.Now(), UploadTotal: atomic.NewInt64(123), DownloadTotal: atomic.NewInt64(456)}}
	var group sync.WaitGroup
	for i := 0; i < 4; i++ {
		group.Add(1)
		go func() {
			defer group.Done()
			for n := 0; n < 25; n++ {
				recordClosedTraffic(tracker)
				handleTrafficInsights("")
			}
		}()
	}
	group.Wait()
	var result struct {
		Ledger *trafficinsights.Ledger `json:"ledger"`
	}
	json.Unmarshal([]byte(handleTrafficInsights("")), &result)
	if result.Ledger.Apps[trafficinsights.Unknown].History.Total != (trafficinsights.Bytes{Up: 123, Down: 456}) {
		t.Fatal("reader/close duplication")
	}
}

func TestTrafficCommandWriteFailureDoesNotPublish(t *testing.T) {
	home := t.TempDir()
	initTrafficHistory(home)
	defer stopTrafficHistory()
	blocked := filepath.Join(home, "traffic_insights", "history.bak.json")
	if err := os.Remove(blocked); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(blocked, 0700); err != nil {
		t.Fatal(err)
	}
	defer os.Remove(blocked)
	var response struct {
		Error string `json:"error"`
	}
	json.Unmarshal([]byte(handleTrafficInsights(`{"action":"apps","enabled":true}`)), &response)
	if response.Error != "storage_write_failed" || trafficHistory.apps.Load() || trafficHistory.ledger.AppsEnabled {
		t.Fatal("failed privacy command was published", response.Error)
	}
}
