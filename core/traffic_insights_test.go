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
	handleTrafficInsights(`{"action":"recording","enabled":true}`)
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

func TestTrafficRecordingDefaultOffDoesNotCollectOrCheckpoint(t *testing.T) {
	home := t.TempDir()
	initTrafficHistory(home)
	defer stopTrafficHistory()
	if trafficHistory.stop != nil || trafficHistory.apps.Load() || trafficHistory.queue.Load() != nil {
		t.Fatal("default-off statistics started background collection")
	}
	statistic.DefaultManager.PushUploaded(false, 123)
	statistic.DefaultManager.PushDownloaded(false, 456)
	handleTrafficInsights("")
	checkpointTrafficHistory()
	trafficSessionBoundary()
	if trafficHistory.ledger.Global.Total != (trafficinsights.Bytes{}) || trafficSessionBytes() != nil {
		t.Fatal("disabled statistics recorded traffic")
	}
	if _, err := os.Stat(filepath.Join(home, "traffic_insights", "history.json")); !os.IsNotExist(err) {
		t.Fatal("disabled statistics created a checkpoint", err)
	}
}

func TestTrafficConcurrentReadersAndClosedCallback(t *testing.T) {
	initTrafficHistory(t.TempDir())
	defer stopTrafficHistory()
	handleTrafficInsights(`{"action":"recording","enabled":true}`)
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

func TestTrafficRecordingPauseResumeAndRestart(t *testing.T) {
	home := t.TempDir()
	initTrafficHistory(home)
	defer stopTrafficHistory()
	statistic.DefaultManager.PushUploaded(false, 500)
	handleTrafficInsights(`{"action":"recording","enabled":true}`)
	handleTrafficInsights(`{"action":"apps","enabled":true}`)
	statistic.DefaultManager.PushUploaded(false, 100)
	statistic.DefaultManager.PushDownloaded(false, 200)
	handleTrafficInsights(`{"action":"recording","enabled":false}`)
	want := trafficinsights.Bytes{Up: 100, Down: 200}
	if trafficHistory.ledger.Global.Total != want || trafficHistory.stop != nil || trafficHistory.apps.Load() {
		t.Fatal("pause did not stop collection and preserve the recorded interval")
	}
	checkpoint := filepath.Join(home, "traffic_insights", "history.json")
	before, _ := os.ReadFile(checkpoint)
	statistic.DefaultManager.PushUploaded(false, 3000)
	recordClosedTraffic(insightTracker{info: &statistic.TrackerInfo{Counted: true, Start: time.Now(), UploadTotal: atomic.NewInt64(999), DownloadTotal: atomic.NewInt64(999)}})
	handleTrafficInsights("")
	checkpointTrafficHistory()
	trafficSessionBoundary()
	after, _ := os.ReadFile(checkpoint)
	if string(before) != string(after) || trafficHistory.ledger.Global.Total != want || len(trafficHistory.ledger.Apps) != 0 {
		t.Fatal("disabled reads/checkpoints wrote or collected traffic")
	}
	stopTrafficHistory()
	initTrafficHistory(home)
	if trafficHistory.ledger.Enabled || trafficHistory.stop != nil || trafficHistory.ledger.Global.Total != want {
		t.Fatal("disabled preference or history was lost on restart")
	}
	handleTrafficInsights(`{"action":"recording","enabled":true}`)
	if trafficHistory.ledger.Global.Total != want || !trafficHistory.apps.Load() {
		t.Fatal("resume backfilled disabled traffic or forgot app preference")
	}
	tracker := insightTracker{info: &statistic.TrackerInfo{Counted: true, Start: time.Now().Add(-time.Hour), UploadTotal: atomic.NewInt64(4000), DownloadTotal: atomic.NewInt64(8000)}}
	recordClosedTraffic(tracker)
	statistic.DefaultManager.PushUploaded(false, 7)
	statistic.DefaultManager.PushDownloaded(false, 11)
	handleTrafficInsights("")
	if trafficHistory.ledger.Global.Total != (trafficinsights.Bytes{Up: 107, Down: 211}) || len(trafficHistory.ledger.Apps) != 0 {
		t.Fatal("resumed samples included traffic from the disabled interval")
	}
	stopTrafficHistory()
	initTrafficHistory(home)
	if !trafficHistory.ledger.Enabled || trafficHistory.stop == nil || !trafficHistory.apps.Load() {
		t.Fatal("enabled preference was lost on restart")
	}
}

func TestTrafficRecordingWriteFailureKeepsCollectionState(t *testing.T) {
	home := t.TempDir()
	initTrafficHistory(home)
	defer stopTrafficHistory()
	blocked := filepath.Join(home, "traffic_insights", "history.bak.json")
	if err := os.Mkdir(blocked, 0700); err != nil {
		t.Fatal(err)
	}
	defer os.Remove(blocked)
	result := handleTrafficInsights(`{"action":"recording","enabled":true}`)
	if !strings.Contains(result, "storage_write_failed") || trafficHistory.ledger.Enabled || trafficHistory.stop != nil {
		t.Fatal("failed enable command was published", result)
	}
	if err := os.Remove(blocked); err != nil {
		t.Fatal(err)
	}
	handleTrafficInsights(`{"action":"recording","enabled":true}`)
	if err := os.Remove(blocked); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(blocked, 0700); err != nil {
		t.Fatal(err)
	}
	result = handleTrafficInsights(`{"action":"recording","enabled":false}`)
	if !strings.Contains(result, "storage_write_failed") || !trafficHistory.ledger.Enabled || trafficHistory.stop == nil {
		t.Fatal("failed disable command was published", result)
	}
}

func TestTrafficRecordingLegacyCheckpointDefaultsOff(t *testing.T) {
	home := t.TempDir()
	initTrafficHistory(home)
	defer stopTrafficHistory()
	handleTrafficInsights(`{"action":"recording","enabled":true}`)
	handleTrafficInsights(`{"action":"apps","enabled":true}`)
	statistic.DefaultManager.PushUploaded(false, 123)
	statistic.DefaultManager.PushDownloaded(false, 456)
	stopTrafficHistory()
	checkpoint := filepath.Join(home, "traffic_insights", "history.json")
	data, err := os.ReadFile(checkpoint)
	if err != nil {
		t.Fatal(err)
	}
	var legacy map[string]json.RawMessage
	if err := json.Unmarshal(data, &legacy); err != nil {
		t.Fatal(err)
	}
	delete(legacy, "enabled")
	data, err = json.Marshal(legacy)
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(checkpoint, data, 0600); err != nil {
		t.Fatal(err)
	}
	initTrafficHistory(home)
	if trafficHistory.ledger.Enabled || trafficHistory.stop != nil || trafficHistory.apps.Load() {
		t.Fatal("legacy checkpoint enabled recording without consent")
	}
	if trafficHistory.ledger.Global.Total != (trafficinsights.Bytes{Up: 123, Down: 456}) || !trafficHistory.ledger.AppsEnabled {
		t.Fatal("migration lost historical bytes or app preference")
	}
	checkpointTrafficHistory()
	after, err := os.ReadFile(checkpoint)
	if err != nil || string(after) != string(data) {
		t.Fatal("disabled migration rewrote the checkpoint", err)
	}
}

func TestTrafficRecordingRejectsInvalidCommands(t *testing.T) {
	initTrafficHistory(t.TempDir())
	defer stopTrafficHistory()
	for _, command := range []string{
		`{"action":"recording"}`,
		`{"action":"recording","enabled":null}`,
		`{"action":"recording","enabled":"true"}`,
		`{"action":"apps"}`,
	} {
		result := handleTrafficInsights(command)
		if !strings.Contains(result, "invalid_request") || trafficHistory.ledger.Enabled || trafficHistory.stop != nil {
			t.Fatal("invalid command changed recording state", command, result)
		}
	}
}

func TestTrafficConcurrentRecordingToggleAndClose(t *testing.T) {
	initTrafficHistory(t.TempDir())
	defer stopTrafficHistory()
	handleTrafficInsights(`{"action":"apps","enabled":true}`)
	tracker := insightTracker{info: &statistic.TrackerInfo{Counted: true, Start: time.Now().Add(-time.Hour), UploadTotal: atomic.NewInt64(123), DownloadTotal: atomic.NewInt64(456)}}
	var group sync.WaitGroup
	group.Add(2)
	go func() {
		defer group.Done()
		for i := 0; i < 20; i++ {
			handleTrafficInsights(`{"action":"recording","enabled":true}`)
			handleTrafficInsights(`{"action":"recording","enabled":false}`)
		}
	}()
	go func() {
		defer group.Done()
		for i := 0; i < 200; i++ {
			recordClosedTraffic(tracker)
			handleTrafficInsights("")
		}
	}()
	group.Wait()
	if trafficHistory.ledger.Enabled || trafficHistory.stop != nil || trafficHistory.queue.Load() != nil || len(trafficHistory.ledger.Apps) != 0 {
		t.Fatal("concurrent toggles left recording active or backfilled old connections")
	}
}
