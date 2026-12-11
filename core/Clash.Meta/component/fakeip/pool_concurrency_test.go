package fakeip

import (
	"fmt"
	"net/netip"
	"os"
	"sync"
	"testing"
	"time"
)

func TestPoolConcurrentFlushAndLookup(t *testing.T) {
	pool, err := New(Options{
		IPNet: netip.MustParsePrefix("198.18.0.0/24"),
		Size:  64,
	})
	if err != nil {
		t.Fatal(err)
	}

	stop := make(chan struct{})
	var readers sync.WaitGroup
	for worker := 0; worker < 4; worker++ {
		readers.Add(1)
		go func(worker int) {
			defer readers.Done()
			for i := 0; ; i++ {
				select {
				case <-stop:
					return
				default:
				}
				ip := pool.Lookup(fmt.Sprintf("flush-%d-%d.example", worker, i%32))
				_, _ = pool.LookBack(ip)
				_ = pool.Exist(ip)
			}
		}(worker)
	}

	for i := 0; i < 100; i++ {
		if err := pool.FlushFakeIP(); err != nil {
			t.Fatal(err)
		}
	}
	close(stop)
	readers.Wait()
}

func TestPoolCloneFromSelfReturns(t *testing.T) {
	pool, err := New(Options{
		IPNet: netip.MustParsePrefix("198.18.0.0/24"),
		Size:  64,
	})
	if err != nil {
		t.Fatal(err)
	}

	done := make(chan struct{})
	go func() {
		pool.CloneFrom(pool)
		close(done)
	}()
	select {
	case <-done:
	case <-time.After(time.Second):
		t.Fatal("CloneFrom(pool) deadlocked")
	}
}

func TestPoolConcurrentStoreStateAndLookup(t *testing.T) {
	pool, path, err := createCachefileStore(Options{
		IPNet: netip.MustParsePrefix("198.18.0.0/24"),
		Size:  64,
	})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() {
		_ = pool.store.(*cachefileStore).cache.DB.Close()
		_ = os.Remove(path)
	})

	stop := make(chan struct{})
	var lookups sync.WaitGroup
	lookups.Add(1)
	go func() {
		defer lookups.Done()
		for i := 0; ; i++ {
			select {
			case <-stop:
				return
			default:
			}
			pool.Lookup(fmt.Sprintf("persist-%d.example", i%64))
		}
	}()

	for i := 0; i < 100; i++ {
		pool.StoreState()
	}
	close(stop)
	lookups.Wait()
}

func TestPoolConcurrentBidirectionalCloneDoesNotDeadlock(t *testing.T) {
	first, err := New(Options{
		IPNet: netip.MustParsePrefix("198.18.0.0/24"),
		Size:  64,
	})
	if err != nil {
		t.Fatal(err)
	}
	second, err := New(Options{
		IPNet: netip.MustParsePrefix("198.18.0.0/24"),
		Size:  64,
	})
	if err != nil {
		t.Fatal(err)
	}

	done := make(chan struct{})
	go func() {
		var clones sync.WaitGroup
		clones.Add(2)
		go func() {
			defer clones.Done()
			for i := 0; i < 200; i++ {
				first.CloneFrom(second)
			}
		}()
		go func() {
			defer clones.Done()
			for i := 0; i < 200; i++ {
				second.CloneFrom(first)
			}
		}()
		clones.Wait()
		close(done)
	}()

	select {
	case <-done:
	case <-time.After(3 * time.Second):
		t.Fatal("concurrent bidirectional CloneFrom deadlocked")
	}
}
