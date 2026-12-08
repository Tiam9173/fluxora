// Package trafficinsights accounts observed cumulative bytes. It neither opens
// connections nor changes routing. All methods are owned by one serialized Core
// collector; UI readers receive detached snapshots.
package trafficinsights

import (
	"encoding/json"
	"sort"
	"time"
)

const (
	Version        = 1
	Unknown        = "unknown"
	MaxApps        = 256
	MaxConnections = 8192
	MaxAppDays     = 10000
)

type Bytes struct {
	Up   int64 `json:"up"`
	Down int64 `json:"down"`
}

func (b Bytes) add(v Bytes) Bytes { return Bytes{b.Up + v.Up, b.Down + v.Down} }
func (b Bytes) sub(v Bytes) Bytes { return Bytes{b.Up - v.Up, b.Down - v.Down} }
func (b Bytes) valid() bool       { return b.Up >= 0 && b.Down >= 0 }

type Bucket struct {
	Bytes
	First   time.Time `json:"first"`
	Last    time.Time `json:"last"`
	Partial bool      `json:"partial"`
}
type History struct {
	Total      Bytes              `json:"total"`
	Unassigned Bytes              `json:"unassigned"`
	Days       map[string]*Bucket `json:"days"`
	Hours      map[string]*Bucket `json:"hours"`
	Months     map[string]*Bucket `json:"months"`
	Partial    bool               `json:"partial"`
}

func newHistory(hours bool) History {
	h := History{Days: map[string]*Bucket{}, Months: map[string]*Bucket{}}
	if hours {
		h.Hours = map[string]*Bucket{}
	}
	return h
}
func put(m map[string]*Bucket, key string, b Bytes, from, to time.Time, partial bool) {
	if m == nil {
		return
	}
	v := m[key]
	if v == nil {
		v = &Bucket{First: from}
		m[key] = v
	}
	v.Bytes = v.Bytes.add(b)
	v.Last = to
	v.Partial = v.Partial || partial
}
func (h *History) record(b Bytes, from, to time.Time) {
	h.Total = h.Total.add(b)
	_, fo := from.Zone()
	_, zo := to.Zone()
	// Strip monotonic readings when detecting a wall-clock adjustment.
	uncertain := to.Round(0).Before(from.Round(0)) || fo != zo || from.Format("2006-01-02") != to.Format("2006-01-02")
	gap := to.Sub(from) > 20*time.Second
	h.Partial = h.Partial || uncertain || gap
	if uncertain {
		h.Unassigned = h.Unassigned.add(b)
		return
	}
	put(h.Days, to.Format("2006-01-02"), b, from, to, gap)
	put(h.Months, to.Format("2006-01"), b, from, to, gap)
	if from.Format("2006-01-02T15") == to.Format("2006-01-02T15") {
		put(h.Hours, to.Format("2006-01-02T15"), b, from, to, gap)
	} else if h.Hours != nil {
		h.Partial = true
		h.Days[to.Format("2006-01-02")].Partial = true
	}
}

type Sample struct {
	Epoch string
	Seq   uint64
	At    time.Time
	Bytes
}
type Identity struct {
	Key    string `json:"key"`
	Name   string `json:"name"`
	Status string `json:"status"`
}
type Connection struct {
	ID          string
	At, Started time.Time
	Bytes
	Identity
	Terminal bool
}
type App struct {
	Identity
	History History   `json:"history"`
	Session Bytes     `json:"session"`
	Since   time.Time `json:"since"`
}
type cursor struct {
	Bytes
	At       time.Time
	Terminal bool
}
type Point struct {
	At time.Time `json:"at"`
	Bytes
}
type Ledger struct {
	Version       int             `json:"version"`
	Enabled       bool            `json:"enabled"`
	Since         time.Time       `json:"since"`
	Updated       time.Time       `json:"updated"`
	Global        History         `json:"global"`
	Session       Bytes           `json:"session"`
	SessionSince  time.Time       `json:"sessionSince"`
	SessionPoints []Point         `json:"sessionPoints"`
	AppsEnabled   bool            `json:"appsEnabled"`
	AppsSince     time.Time       `json:"appsSince"`
	AppsPartial   bool            `json:"appsPartial"`
	Apps          map[string]*App `json:"apps"`
	RetainedFrom  string          `json:"retainedFrom"`
	Warning       string          `json:"warning,omitempty"`
	last          *Sample
	retired       map[string]bool
	connections   map[string]cursor
	terminalFloor time.Time
	lastPrune     time.Time
}

func New(now time.Time) *Ledger {
	return &Ledger{Version: Version, Since: now, Updated: now, Global: newHistory(true), SessionSince: now, Apps: map[string]*App{}, connections: map[string]cursor{}}
}

func (l *Ledger) Observe(s Sample) {
	if !s.Bytes.valid() || s.At.IsZero() || s.Epoch == "" {
		l.Global.Partial = true
		return
	}
	if l.last != nil && s.Epoch == l.last.Epoch && s.Seq <= l.last.Seq {
		return
	}
	if l.retired[s.Epoch] {
		return
	}
	prev := l.last
	l.last = &s
	l.Updated = s.At
	if prev == nil || s.Epoch != prev.Epoch || !s.Bytes.sub(prev.Bytes).valid() {
		l.Global.Partial = l.Global.Partial || s.Bytes != (Bytes{})
		if prev != nil && s.Epoch != prev.Epoch {
			if l.retired == nil {
				l.retired = map[string]bool{}
			}
			l.retired[prev.Epoch] = true
			l.connections = map[string]cursor{}
			l.AppsPartial = true
		}
		return
	}
	delta := s.Bytes.sub(prev.Bytes)
	l.Global.record(delta, prev.At, s.At)
	l.Session = l.Session.add(delta)
	point := Point{At: s.At, Bytes: delta}
	if len(l.SessionPoints) == 240 {
		copy(l.SessionPoints, l.SessionPoints[1:])
		l.SessionPoints[239] = point
	} else {
		l.SessionPoints = append(l.SessionPoints, point)
	}
	if l.lastPrune.IsZero() || s.At.Sub(l.lastPrune) >= time.Hour {
		l.Prune(s.At)
		l.lastPrune = s.At
	}
}
func (l *Ledger) ResetSession(now time.Time) {
	l.Session = Bytes{}
	l.SessionSince = now
	l.SessionPoints = nil
	for _, a := range l.Apps {
		a.Session = Bytes{}
	}
	for id, c := range l.connections {
		if !c.Terminal {
			c.At = now
			l.connections[id] = c
		}
	}
}

// Clone keeps volatile deduplication baselines for transactional commands.
// Connection identifiers are never persisted.
func (l *Ledger) Clone() *Ledger {
	data, _ := json.Marshal(l)
	var copy Ledger
	_ = json.Unmarshal(data, &copy)
	copy.last = l.last
	copy.retired = l.retired
	copy.lastPrune = l.lastPrune
	copy.terminalFloor = l.terminalFloor
	copy.connections = make(map[string]cursor, len(l.connections))
	for k, v := range l.connections {
		copy.connections[k] = v
	}
	return &copy
}
func (l *Ledger) SetApps(on bool, now time.Time) {
	if l.AppsEnabled == on {
		return
	}
	l.AppsEnabled = on
	l.connections = map[string]cursor{}
	if on {
		l.AppsSince = now
	}
	l.AppsPartial = true
}

// SetEnabled starts a fresh observation window without deleting recorded bytes.
// The collector samples a new baseline before recording more traffic, so time
// spent disabled is never backfilled into either global or application history.
func (l *Ledger) SetEnabled(on bool, now time.Time) {
	if l.Enabled == on {
		return
	}
	l.Enabled = on
	l.last = nil
	l.connections = map[string]cursor{}
	l.terminalFloor = now
	l.Updated = now
	if on && len(l.Global.Days) == 0 && l.Global.Total == (Bytes{}) {
		l.Since = now
		l.SessionSince = now
	} else {
		l.Global.Partial = true
	}
	l.AppsPartial = true
	if on && l.AppsEnabled {
		l.AppsSince = now
	}
}
func (l *Ledger) ClearGlobal(now time.Time) {
	l.Global = newHistory(true)
	l.Since = now
	l.RetainedFrom = ""
}
func (l *Ledger) ClearApps(key string, now time.Time) {
	if key == "" {
		l.Apps = map[string]*App{}
		l.AppsSince = now
	} else {
		delete(l.Apps, key)
	}
	// Keep connection baselines: future samples must not re-add cleared bytes.
	l.AppsPartial = true
}
func (l *Ledger) ObserveConnection(c Connection) {
	if !l.AppsEnabled || c.ID == "" || c.At.IsZero() {
		return
	}
	if !c.Bytes.valid() {
		l.AppsPartial = true
		return
	}
	prev, exists := l.connections[c.ID]
	if exists && (prev.Terminal || !c.At.After(prev.At)) {
		return
	}
	if !exists && !c.At.After(l.terminalFloor) {
		return
	}
	if !exists && len(l.connections) >= MaxConnections {
		l.AppsPartial = true
		return
	}
	if exists && !c.Bytes.sub(prev.Bytes).valid() {
		l.AppsPartial = true
		return
	}
	l.connections[c.ID] = cursor{Bytes: c.Bytes, At: c.At, Terminal: c.Terminal}
	from := prev.At
	delta := c.Bytes.sub(prev.Bytes)
	if !exists {
		// Tracker creation time is assigned by Core, not inferred from traffic.
		if c.Started.Before(l.AppsSince) || c.Started.IsZero() || c.Started.After(c.At) {
			l.AppsPartial = true
			return
		}
		from = c.Started
		delta = c.Bytes
	}
	id := c.Identity
	if id.Key == "" || len(id.Key) > 160 || len(id.Name) > 256 {
		id = Identity{Key: Unknown, Name: Unknown, Status: "unattributed"}
	}
	a := l.Apps[id.Key]
	if a == nil {
		if len(l.Apps) >= MaxApps-1 && id.Key != Unknown {
			id = Identity{Key: Unknown, Name: Unknown, Status: "unattributed"}
			l.AppsPartial = true
			a = l.Apps[Unknown]
		}
		if a == nil {
			a = &App{Identity: id, History: newHistory(false), Since: from}
			l.Apps[id.Key] = a
		}
	}
	a.History.record(delta, from, c.At)
	if !from.Before(l.SessionSince) {
		a.Session = a.Session.add(delta)
	} else {
		l.AppsPartial = true
	}
}
func (l *Ledger) Prune(now time.Time) {
	day := now.AddDate(0, -13, 0).Format("2006-01-02")
	hour := now.AddDate(0, 0, -45).Format("2006-01-02T15")
	month := now.AddDate(-1, 0, 0).Format("2006-01")
	trim := func(h *History) {
		for k := range h.Days {
			if k < day {
				delete(h.Days, k)
				l.RetainedFrom = day
			}
		}
		for k := range h.Hours {
			if k < hour {
				delete(h.Hours, k)
			}
		}
		for k := range h.Months {
			if k < month {
				delete(h.Months, k)
			}
		}
	}
	trim(&l.Global)
	type oldBucket struct{ key, app string }
	var old []oldBucket
	for id, a := range l.Apps {
		trim(&a.History)
		for k := range a.History.Days {
			old = append(old, oldBucket{k, id})
		}
	}
	if len(old) > MaxAppDays {
		sort.Slice(old, func(i, j int) bool { return old[i].key < old[j].key })
		for _, v := range old[:len(old)-MaxAppDays] {
			delete(l.Apps[v.app].History.Days, v.key)
			l.Apps[v.app].History.Partial = true
		}
		l.AppsPartial = true
	}
	for id, c := range l.connections {
		if c.Terminal && now.Sub(c.At) > time.Minute*10 {
			delete(l.connections, id)
			if c.At.After(l.terminalFloor) {
				l.terminalFloor = c.At
			}
		}
	}
}
