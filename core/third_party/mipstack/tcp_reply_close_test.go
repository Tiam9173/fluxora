package mipstack

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net"
	"net/netip"
	"syscall"
	"testing"
	"time"
)

// A request/response server may close as soon as it has consumed the request
// and queued its reply. Receive processing must not reset that completed read
// merely because the application closed while the actor was still processing
// the same packet.
func TestTCPReplyThenImmediateClose(t *testing.T) {
	for _, network := range []string{"tcp4", "tcp6"} {
		t.Run(network, func(t *testing.T) {
			clientAddress := netip.MustParseAddr("192.0.2.1")
			serverAddress := netip.MustParseAddr("192.0.2.2")
			if network == "tcp6" {
				clientAddress = netip.MustParseAddr("2001:db8::1")
				serverAddress = netip.MustParseAddr("2001:db8::2")
			}
			client, server := newStackPair(t, clientAddress, serverAddress, 1400)
			newStackBridge(t, client, server)
			ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
			defer cancel()
			listener, err := server.ListenTCP(ctx, network, netip.AddrPortFrom(serverAddress, 0))
			if err != nil {
				t.Fatal(err)
			}
			defer listener.Close()
			endpoint := listener.Addr().(*net.TCPAddr).AddrPort()
			const iterations = 256
			serverDone := make(chan error, 1)
			go func() {
				for index := 0; index < iterations; index++ {
					connection, acceptErr := listener.Accept()
					if acceptErr != nil {
						serverDone <- acceptErr
						return
					}
					_ = connection.SetDeadline(time.Now().Add(2 * time.Second))
					_, copyErr := io.CopyN(connection, connection, 5)
					closeErr := connection.Close()
					if copyErr != nil || closeErr != nil {
						serverDone <- fmt.Errorf("reply %d: copy=%v close=%v", index, copyErr, closeErr)
						return
					}
				}
				serverDone <- nil
			}()
			for index := 0; index < iterations; index++ {
				connection, dialErr := client.DialTCP(ctx, network, netip.AddrPort{}, endpoint)
				if dialErr != nil {
					t.Fatal(dialErr)
				}
				_ = connection.SetDeadline(time.Now().Add(2 * time.Second))
				if _, err = io.WriteString(connection, "hello"); err != nil {
					connection.Close()
					t.Fatal(err)
				}
				response, readErr := io.ReadAll(io.LimitReader(connection, 6))
				connection.Close()
				if readErr != nil || string(response) != "hello" {
					t.Fatalf("reply %d = %q, %v; want complete reply followed by EOF", index, response, readErr)
				}
			}
			select {
			case err = <-serverDone:
				if err != nil {
					t.Fatal(err)
				}
			case <-ctx.Done():
				t.Fatal(ctx.Err())
			}
		})
	}
}

// Graceful close must still become abortive when genuinely new data arrives
// after the application can no longer read it.
func TestTCPNewDataAfterCloseResets(t *testing.T) {
	clientAddress := netip.MustParseAddr("192.0.2.3")
	serverAddress := netip.MustParseAddr("192.0.2.4")
	client, server := newStackPair(t, clientAddress, serverAddress, 1400)
	newStackBridge(t, client, server)
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	listener, err := server.ListenTCP(ctx, "tcp4", netip.AddrPortFrom(serverAddress, 0))
	if err != nil {
		t.Fatal(err)
	}
	defer listener.Close()
	connection, err := client.DialTCP(ctx, "tcp4", netip.AddrPort{}, listener.Addr().(*net.TCPAddr).AddrPort())
	if err != nil {
		t.Fatal(err)
	}
	defer connection.Close()
	_ = connection.SetDeadline(time.Now().Add(2 * time.Second))
	accepted, err := listener.Accept()
	if err != nil {
		t.Fatal(err)
	}
	if err = accepted.Close(); err != nil {
		t.Fatal(err)
	}
	var buffer [1]byte
	if n, readErr := connection.Read(buffer[:]); n != 0 || readErr != io.EOF {
		t.Fatalf("graceful close = %d, %v; want EOF", n, readErr)
	}
	if _, err = io.WriteString(connection, "late"); err != nil {
		t.Fatal(err)
	}
	tcp := connection.(*TCPConn)
	select {
	case <-tcp.done:
		tcp.mu.Lock()
		terminalErr := tcp.terminalErr
		tcp.mu.Unlock()
		if !errors.Is(terminalErr, syscall.ECONNRESET) {
			t.Fatalf("late data error = %v; want connection reset", terminalErr)
		}
	case <-ctx.Done():
		t.Fatal("late data did not reset the closed receiver")
	}
}
