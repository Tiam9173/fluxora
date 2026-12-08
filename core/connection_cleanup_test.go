package main

import (
	"errors"
	"fmt"
	"testing"
	"time"

	"github.com/metacubex/mihomo/tunnel/statistic"
)

type cleanupTracker struct {
	statistic.Tracker
	id      string
	closeFn func() error
}

func (c *cleanupTracker) ID() string                   { return c.id }
func (c *cleanupTracker) Close() error                 { return c.closeFn() }
func (c *cleanupTracker) Info() *statistic.TrackerInfo { return &statistic.TrackerInfo{} }

func TestConnectionCleanupContinuesAfterCloseError(t *testing.T) {
	closed := 0
	for i := 0; i < 3; i++ {
		tracker := &cleanupTracker{id: fmt.Sprintf("cleanup-error-%d", i), closeFn: func() error {
			closed++
			return errors.New("already closed")
		}}
		statistic.DefaultManager.Join(tracker)
		t.Cleanup(func() { statistic.DefaultManager.Leave(tracker) })
	}
	closeConnections()
	if closed != 3 {
		t.Fatalf("retired %d of 3 connections after a close error", closed)
	}
}

func TestConnectionCleanupDoesNotHoldLifecycleLock(t *testing.T) {
	for _, single := range []bool{false, true} {
		t.Run(fmt.Sprint("single=", single), func(t *testing.T) {
			entered, release, done := make(chan struct{}), make(chan struct{}), make(chan struct{})
			tracker := &cleanupTracker{id: "slow-close", closeFn: func() error {
				close(entered)
				<-release
				return nil
			}}
			statistic.DefaultManager.Join(tracker)
			defer statistic.DefaultManager.Leave(tracker)
			go func() {
				defer close(done)
				if single {
					handleCloseConnection(tracker.id)
				} else {
					handleCloseConnections()
				}
			}()
			defer func() { close(release); <-done }()
			select {
			case <-entered:
			case <-time.After(time.Second):
				t.Fatal("cleanup did not start")
			}
			if !runLock.TryLock() {
				t.Fatal("a slow connection close blocked core lifecycle operations")
			}
			runLock.Unlock()
		})
	}
}
