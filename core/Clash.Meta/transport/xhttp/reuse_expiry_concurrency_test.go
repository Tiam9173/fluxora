package xhttp

import (
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func TestReuseManagerDoesNotReturnEntryClosedDuringExpiry(t *testing.T) {
	var created atomic.Int64
	manager, err := NewReuseManager(&ReuseConfig{
		MaxConcurrency:   "4",
		MaxConnections:   "2",
		HMaxRequestTimes: "50",
		HMaxReusableSecs: "1",
	}, makeTestTransportFactory(&created))
	if err != nil {
		t.Fatal(err)
	}
	defer manager.Close()

	stop := make(chan struct{})
	timer := time.AfterFunc(1200*time.Millisecond, func() { close(stop) })
	defer timer.Stop()

	var wg sync.WaitGroup
	errs := make(chan string, 1)
	for i := 0; i < 8; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for {
				select {
				case <-stop:
					return
				default:
				}

				transport := manager.GetTransport().(*ReuseTransport)
				if transport.entry.isClosed() {
					select {
					case errs <- "GetTransport returned a closed entry":
					default:
					}
					return
				}
				_ = transport.Close()
			}
		}()
	}

	wg.Wait()
	select {
	case err := <-errs:
		t.Fatal(err)
	default:
	}
}
