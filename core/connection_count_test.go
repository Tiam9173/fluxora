package main

import (
	"encoding/json"
	"fmt"
	"testing"

	"github.com/metacubex/mihomo/tunnel/statistic"
)

type connectionCountTracker struct {
	statistic.Tracker
	id          string
	info        *statistic.TrackerInfo
	panicOnInfo bool
}

func (c *connectionCountTracker) ID() string { return c.id }
func (c *connectionCountTracker) Close() error {
	return nil
}
func (c *connectionCountTracker) Info() *statistic.TrackerInfo {
	if c.panicOnInfo {
		panic("count-only request built a connection snapshot")
	}
	return c.info
}

func TestHandleGetConnectionCountDoesNotBuildSnapshot(t *testing.T) {
	before := statistic.DefaultManager.ConnectionCount()
	tracker := &connectionCountTracker{
		id:          "count-only-test",
		panicOnInfo: true,
	}
	statistic.DefaultManager.Join(tracker)
	t.Cleanup(func() {
		tracker.panicOnInfo = false
		statistic.DefaultManager.Leave(tracker)
	})

	if got, want := handleGetConnectionCount(), before+1; got != want {
		t.Fatalf("connection count = %d, want %d", got, want)
	}
}

func TestIsConnectionCountRequest(t *testing.T) {
	tests := []struct {
		name string
		data interface{}
		want bool
	}{
		{name: "count-only", data: map[string]interface{}{"countOnly": true}, want: true},
		{name: "full-snapshot", data: nil, want: false},
		{name: "unknown-option", data: map[string]interface{}{"countOnly": "true"}, want: false},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			if got := isConnectionCountRequest(test.data); got != test.want {
				t.Fatalf("isConnectionCountRequest(%#v) = %v, want %v", test.data, got, test.want)
			}
		})
	}
}

func BenchmarkConnectionCountVsSnapshot(b *testing.B) {
	for _, count := range []int{1000, 5000} {
		manager := &statistic.Manager{}
		for i := 0; i < count; i++ {
			manager.Join(&connectionCountTracker{
				id: fmt.Sprintf("benchmark-%d", i),
				info: &statistic.TrackerInfo{
					Rule:        "MATCH",
					RulePayload: "fixture.example.test",
					Chain:       []string{"proxy", "direct"},
				},
			})
		}

		b.Run(fmt.Sprintf("%d/count-only", count), func(b *testing.B) {
			b.ReportAllocs()
			for i := 0; i < b.N; i++ {
				if got := manager.ConnectionCount(); got != count {
					b.Fatalf("connection count = %d, want %d", got, count)
				}
			}
		})
		b.Run(fmt.Sprintf("%d/snapshot-json", count), func(b *testing.B) {
			b.ReportAllocs()
			for i := 0; i < b.N; i++ {
				if _, err := json.Marshal(manager.Snapshot()); err != nil {
					b.Fatal(err)
				}
			}
		})
	}
}
