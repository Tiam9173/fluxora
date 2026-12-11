package outboundgroup

import (
	"errors"
	"sync"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

func TestGroupBaseConcurrentHealthChecksAndSuccesses(t *testing.T) {
	group := NewGroupBase(GroupBaseOption{
		Name: "test-group",
		Type: C.URLTest,
	})
	const workers = 64
	start := make(chan struct{})
	var callers sync.WaitGroup
	for i := 0; i < workers; i++ {
		callers.Add(2)
		go func() {
			defer callers.Done()
			<-start
			group.healthCheck()
		}()
		go func() {
			defer callers.Done()
			<-start
			group.onDialSuccess()
		}()
	}
	close(start)
	callers.Wait()
}

func TestGroupBaseFailureCallbackRunsAfterReleasingCounterLock(t *testing.T) {
	group := NewGroupBase(GroupBaseOption{
		Name:           "test-group",
		Type:           C.URLTest,
		TestTimeout:    5_000,
		MaxFailedTimes: 2,
	})
	callbackDone := make(chan struct{})
	callbackRanWhileLocked := false
	callback := func() {
		callbackRanWhileLocked = !group.failedTestMux.TryLock()
		if !callbackRanWhileLocked {
			group.failedTestMux.Unlock()
		}
		close(callbackDone)
	}
	failure := errors.New("i/o timeout")

	group.onDialFailed(C.Shadowsocks, failure, callback)
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		group.failedTestMux.Lock()
		firstFailureRecorded := group.failedTimes == 1
		group.failedTestMux.Unlock()
		if firstFailureRecorded {
			break
		}
		time.Sleep(time.Millisecond)
	}

	group.onDialFailed(C.Shadowsocks, failure, callback)
	select {
	case <-callbackDone:
		if callbackRanWhileLocked {
			t.Fatal("failure callback ran while the counter lock was held")
		}
	case <-time.After(time.Second):
		t.Fatal("failure callback did not complete")
	}
}

func TestGroupBaseExpiredFailureWindowStartsAtOne(t *testing.T) {
	group := NewGroupBase(GroupBaseOption{
		Name:           "test-group",
		Type:           C.URLTest,
		TestTimeout:    50,
		MaxFailedTimes: 2,
	})
	group.failedTestMux.Lock()
	group.failedTimes = 1
	group.failedTime = time.Now().Add(-time.Second)
	group.failedTestMux.Unlock()

	triggered := make(chan struct{}, 1)
	callback := func() { triggered <- struct{}{} }
	failure := errors.New("i/o timeout")
	group.onDialFailed(C.Shadowsocks, failure, callback)

	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		group.failedTestMux.Lock()
		count := group.failedTimes
		updated := time.Since(group.failedTime) < time.Second
		group.failedTestMux.Unlock()
		if count == 1 && updated {
			break
		}
		time.Sleep(time.Millisecond)
	}

	group.failedTestMux.Lock()
	count := group.failedTimes
	updated := time.Since(group.failedTime) < time.Second
	group.failedTestMux.Unlock()
	if count != 1 || !updated {
		t.Fatalf("failure after expiry did not start a new window: failedTimes=%d, updated=%t", count, updated)
	}

	group.onDialFailed(C.Shadowsocks, failure, callback)
	select {
	case <-triggered:
	case <-time.After(time.Second):
		t.Fatal("second failure in the new window did not trigger the callback")
	}
}
