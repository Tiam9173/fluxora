package main

import (
	"core/trafficinsights"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"path/filepath"
	"runtime"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/tunnel/statistic"
)

// One owner in the existing Core, independent of Flutter isolates or pages.
var trafficHistory struct {
	sync.Mutex
	ledger    *trafficinsights.Ledger
	store     *trafficinsights.Store
	stop      chan struct{}
	epoch     string
	home      string
	seq       uint64
	err       string
	lastFlush time.Time
	apps      atomic.Bool
	dropped   atomic.Bool
	queue     atomic.Pointer[trafficCloseQueue]
}

type trafficCloseQueue struct {
	events chan trafficinsights.Connection
}

func initTrafficHistory(home string) {
	trafficHistory.Lock()
	defer trafficHistory.Unlock()
	if trafficHistory.store != nil {
		return
	}
	trafficHistory.home = home
	now := trafficNow()
	s, l, err := trafficinsights.Open(filepath.Join(home, "traffic_insights"), now)
	if err != nil {
		trafficHistory.err = "storage_unavailable"
		return
	}
	trafficHistory.store = s
	trafficHistory.ledger = l
	trafficHistory.err = ""
	trafficHistory.epoch = time.Now().UTC().Format(time.RFC3339Nano)
	if l.Enabled {
		l.ResetSession(now)
	}
	// New process = new observation window; never backfill pre-observation apps.
	if l.Enabled && l.AppsEnabled {
		l.AppsSince = now
		l.AppsPartial = true
	}
	updateTrafficCollection()
	flushTrafficHistory()
}

// Caller holds the history lock. Disabling releases the timer and close queue;
// the store remains the single owner so history can still be read or managed.
func updateTrafficCollection() {
	l := trafficHistory.ledger
	on := l != nil && l.Enabled
	if !on {
		trafficHistory.apps.Store(false)
		trafficHistory.queue.Store(nil)
		trafficHistory.dropped.Store(false)
		if trafficHistory.stop != nil {
			close(trafficHistory.stop)
			trafficHistory.stop = nil
		}
		return
	}
	if l.AppsEnabled && trafficHistory.queue.Load() == nil {
		trafficHistory.queue.Store(&trafficCloseQueue{events: make(chan trafficinsights.Connection, 1024)})
	}
	trafficHistory.apps.Store(l.AppsEnabled)
	if !l.AppsEnabled {
		trafficHistory.queue.Store(nil)
	}
	if trafficHistory.stop != nil {
		return
	}
	stop := make(chan struct{})
	trafficHistory.stop = stop
	sampleTrafficHistory(false)
	go func() {
		ticker := time.NewTicker(5 * time.Second)
		defer ticker.Stop()
		for {
			select {
			case <-stop:
				return
			case <-ticker.C:
				trafficHistory.Lock()
				if trafficHistory.stop == stop {
					sampleTrafficHistory(true)
					if time.Since(trafficHistory.lastFlush) >= 30*time.Second {
						flushTrafficHistory()
					}
				}
				trafficHistory.Unlock()
			}
		}
	}()
}

// Caller holds the history lock. Range avoids Snapshot's runtime.ReadMemStats.
func sampleTrafficHistory(apps bool) {
	l := trafficHistory.ledger
	if l == nil || !l.Enabled {
		return
	}
	up, down := statistic.DefaultManager.TotalTraffic(false)
	now := trafficNow()
	trafficHistory.seq++
	l.Observe(trafficinsights.Sample{Epoch: trafficHistory.epoch, Seq: trafficHistory.seq, At: now, Bytes: trafficinsights.Bytes{Up: up, Down: down}})
	if !apps || !l.AppsEnabled {
		return
	}
	queue := trafficHistory.queue.Load()
	if queue == nil {
		return
	}
	for {
		select {
		case c := <-queue.events:
			l.ObserveConnection(connectionCalendar(c, now.Location()))
		default:
			goto drained
		}
	}
drained:
	count := 0
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		if observation, ok := trafficConnection(c, false); ok {
			l.ObserveConnection(connectionCalendar(observation, now.Location()))
		}
		count++
		return count < trafficinsights.MaxConnections
	})
	if count >= trafficinsights.MaxConnections || trafficHistory.dropped.Swap(false) {
		l.AppsPartial = true
	}
	l.Prune(now)
}

func connectionCalendar(c trafficinsights.Connection, zone *time.Location) trafficinsights.Connection {
	c.At = c.At.In(zone)
	c.Started = c.Started.In(zone)
	return c
}
func flushTrafficHistory() {
	if trafficHistory.store == nil || !trafficHistory.ledger.Enabled {
		return
	}
	if err := trafficHistory.store.Save(trafficHistory.ledger); err != nil {
		trafficHistory.err = "storage_write_failed"
	} else {
		trafficHistory.err = ""
	}
	trafficHistory.lastFlush = time.Now()
}
func stopTrafficHistory() {
	trafficHistory.Lock()
	defer trafficHistory.Unlock()
	if trafficHistory.store == nil {
		trafficHistory.home = ""
		return
	}
	trafficHistory.apps.Store(false)
	sampleTrafficHistory(true)
	flushTrafficHistory()
	trafficHistory.queue.Store(nil)
	if trafficHistory.stop != nil {
		close(trafficHistory.stop)
		trafficHistory.stop = nil
	}
	trafficHistory.store.Close()
	trafficHistory.store = nil
	trafficHistory.ledger = nil
	trafficHistory.home = ""
}
func trafficSessionBoundary() {
	trafficHistory.Lock()
	defer trafficHistory.Unlock()
	if trafficHistory.ledger == nil || !trafficHistory.ledger.Enabled {
		return
	}
	sampleTrafficHistory(true)
	trafficHistory.ledger.ResetSession(trafficNow())
	flushTrafficHistory()
}

func checkpointTrafficHistory() {
	trafficHistory.Lock()
	defer trafficHistory.Unlock()
	sampleTrafficHistory(true)
	flushTrafficHistory()
}
func trafficCounterReset() {
	trafficHistory.Lock()
	defer trafficHistory.Unlock()
	sampleTrafficHistory(true)
	statistic.DefaultManager.ResetStatistic()
	// Counter resets are not new connection epochs: preserve app cursors.
	sampleTrafficHistory(false)
	flushTrafficHistory()
}
func trafficSessionBytes() *trafficinsights.Bytes {
	trafficHistory.Lock()
	defer trafficHistory.Unlock()
	l := trafficHistory.ledger
	if l == nil || !l.Enabled {
		return nil
	}
	sampleTrafficHistory(false)
	b := l.Session
	return &b
}
func recordClosedTraffic(c statistic.Tracker) {
	if !trafficHistory.apps.Load() {
		return
	}
	queue := trafficHistory.queue.Load()
	if queue == nil {
		return
	}
	observation, ok := trafficConnection(c, true)
	if !ok {
		return
	}
	// Never wait for filesystem or UI work on a connection close path.
	select {
	case queue.events <- observation:
	default:
		trafficHistory.dropped.Store(true)
	}
}
func trafficConnection(c statistic.Tracker, terminal bool) (trafficinsights.Connection, bool) {
	i := c.Info()
	if !i.Counted {
		return trafficinsights.Connection{}, false
	}
	id := trafficinsights.Identity{}
	if runtime.GOOS == "android" && i.Metadata != nil {
		id = trafficinsights.Identity{Key: i.Metadata.TrafficAppKey, Name: i.Metadata.TrafficAppName, Status: i.Metadata.TrafficAppStatus}
	}
	if runtime.GOOS != "android" && i.Metadata != nil && filepath.IsAbs(i.Metadata.ProcessPath) {
		path := filepath.Clean(i.Metadata.ProcessPath)
		if runtime.GOOS == "windows" {
			path = strings.ToLower(path)
		}
		sum := sha256.Sum256([]byte(runtime.GOOS + "\x00" + strconv.FormatUint(uint64(i.Metadata.Uid), 10) + "\x00" + path))
		id = trafficinsights.Identity{Key: hex.EncodeToString(sum[:]), Name: filepath.Base(path), Status: "process"}
	}
	return trafficinsights.Connection{ID: c.ID(), At: time.Now(), Started: i.Start, Bytes: trafficinsights.Bytes{Up: i.UploadTotal.Load(), Down: i.DownloadTotal.Load()}, Identity: id, Terminal: terminal}, true
}
func handleTrafficInsights(command string) string {
	trafficHistory.Lock()
	if trafficHistory.ledger == nil && trafficHistory.home != "" {
		home := trafficHistory.home
		trafficHistory.Unlock()
		initTrafficHistory(home)
		trafficHistory.Lock()
	}
	defer trafficHistory.Unlock()
	l := trafficHistory.ledger
	if l == nil {
		return `{"error":"statistics_unavailable"}`
	}
	var request struct {
		Action  string `json:"action"`
		Enabled *bool  `json:"enabled"`
		Key     string `json:"key"`
	}
	if command != "" && json.Unmarshal([]byte(command), &request) != nil {
		return `{"error":"invalid_request"}`
	}
	if (request.Action == "recording" || request.Action == "apps") && request.Enabled == nil {
		return `{"error":"invalid_request"}`
	}
	sampleTrafficHistory(true)
	if request.Action != "" {
		candidate := l.Clone()
		now := trafficNow()
		switch request.Action {
		case "recording":
			candidate.SetEnabled(*request.Enabled, now)
		case "resetSession":
			candidate.ResetSession(now)
		case "apps":
			candidate.SetApps(*request.Enabled, now)
		case "clearGlobal":
			candidate.ClearGlobal(now)
		case "clearApps":
			candidate.ClearApps(request.Key, now)
		default:
			return `{"error":"invalid_action"}`
		}
		if err := trafficHistory.store.Save(candidate); err != nil {
			return `{"error":"storage_write_failed"}`
		}
		trafficHistory.ledger = candidate
		l = candidate
		if request.Action == "recording" || request.Action == "apps" {
			updateTrafficCollection()
		}
		trafficHistory.err = ""
		trafficHistory.lastFlush = time.Now()
	}
	data, err := json.Marshal(struct {
		Ledger     *trafficinsights.Ledger `json:"ledger"`
		Error      string                  `json:"error,omitempty"`
		Platform   string                  `json:"platform"`
		Comparable bool                    `json:"comparable"`
	}{l, trafficHistory.err, runtime.GOOS, false})
	if err != nil {
		return `{"error":"encode_failed"}`
	}
	return string(data)
}
