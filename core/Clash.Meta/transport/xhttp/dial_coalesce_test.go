package xhttp

import (
	"context"
	"io"
	"net"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/http"
	"github.com/metacubex/http/http2"
)

func TestTransportCoalescesHTTP2ColdStartDials(t *testing.T) {
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = listener.Close() })

	var serverConnections sync.Map
	server := &http2.Server{}
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			serverConnections.Store(conn, struct{}{})
			go server.ServeConn(conn, &http2.ServeConnOpts{
				Handler: http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
					w.WriteHeader(http.StatusOK)
				}),
			})
		}
	}()
	t.Cleanup(func() {
		serverConnections.Range(func(key, _ any) bool {
			_ = key.(net.Conn).Close()
			return true
		})
	})

	var dialCount atomic.Int32
	transport := NewTransport(
		func(ctx context.Context) (net.Conn, error) {
			dialCount.Add(1)
			time.Sleep(40 * time.Millisecond)
			return (&net.Dialer{}).DialContext(ctx, "tcp", listener.Addr().String())
		},
		func(_ context.Context, conn net.Conn, _ bool) (net.Conn, error) {
			return conn, nil
		},
		nil,
		[]string{"h2"},
		0,
		0,
	).(*http.Transport)
	t.Cleanup(transport.CloseIdleConnections)

	const workers = 12
	start := make(chan struct{})
	errs := make(chan error, workers)
	var wg sync.WaitGroup
	for i := 0; i < workers; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			<-start
			req, err := http.NewRequestWithContext(context.Background(), http.MethodGet, "https://example.test/", nil)
			if err != nil {
				errs <- err
				return
			}
			resp, err := transport.RoundTrip(req)
			if err != nil {
				errs <- err
				return
			}
			_, _ = io.Copy(io.Discard, resp.Body)
			_ = resp.Body.Close()
		}()
	}

	close(start)
	wg.Wait()
	close(errs)
	for err := range errs {
		t.Fatalf("RoundTrip failed: %v", err)
	}
	if got := dialCount.Load(); got != 1 {
		t.Fatalf("cold-start HTTP/2 requests opened %d connections, want 1", got)
	}
}
