package snell

import (
	"bufio"
	"errors"
	"net"
	"os"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
	snellTransport "github.com/metacubex/mihomo/transport/snell"
)

type deadlineTrackingConn struct {
	net.Conn
	readDeadlineCalls atomic.Int32
}

func (c *deadlineTrackingConn) SetReadDeadline(t time.Time) error {
	c.readDeadlineCalls.Add(1)
	return c.Conn.SetReadDeadline(t)
}

type snellTCPConnCapture struct {
	conn chan net.Conn
}

func (t *snellTCPConnCapture) HandleTCPConn(conn net.Conn, _ *constant.Metadata) {
	t.conn <- conn
}

func (*snellTCPConnCapture) HandleUDPPacket(constant.UDPPacket, *constant.Metadata) {}

func (*snellTCPConnCapture) NatTable() constant.NatTable { return nil }

func TestHandleTCPReadDeadlineDoesNotInterruptSnellRecordRead(t *testing.T) {
	clientRaw, serverRaw := net.Pipe()
	trackedServer := &deadlineTrackingConn{Conn: serverRaw}
	t.Cleanup(func() {
		_ = clientRaw.Close()
		_ = serverRaw.Close()
	})

	const psk = "deadline-test-key"
	client := snellTransport.StreamConn(clientRaw, []byte(psk), snellTransport.Version4)
	server := snellTransport.ServerStreamConn(trackedServer, []byte(psk), snellTransport.Version4)
	tunnel := &snellTCPConnCapture{conn: make(chan net.Conn, 1)}
	request := append([]byte{byte(len("example.com"))}, []byte("example.com")...)
	request = append(request, 0x01, 0xbb)

	clientWrite := make(chan error, 1)
	go func() {
		_, err := client.Write(request)
		clientWrite <- err
	}()

	listener := &Listener{}
	handleResult := make(chan error, 1)
	go func() {
		_, err := listener.handleTCP(server, bufio.NewReader(server), true, "", tunnel)
		handleResult <- err
	}()

	var proxied net.Conn
	select {
	case proxied = <-tunnel.conn:
	case <-time.After(time.Second):
		t.Fatal("timed out waiting for the parsed Snell request")
	}
	select {
	case err := <-clientWrite:
		if err != nil {
			t.Fatalf("write Snell request: %v", err)
		}
	case <-time.After(time.Second):
		t.Fatal("Snell request write did not finish")
	}
	select {
	case err := <-handleResult:
		if err != nil {
			t.Fatalf("handle Snell request: %v", err)
		}
	case <-time.After(time.Second):
		t.Fatal("handleTCP did not return after handing off the request")
	}

	if err := proxied.SetReadDeadline(time.Now().Add(30 * time.Millisecond)); err != nil {
		t.Fatalf("set sniff deadline: %v", err)
	}
	readResult := make(chan error, 1)
	go func() {
		_, err := proxied.Read(make([]byte, 8))
		readResult <- err
	}()
	select {
	case err := <-readResult:
		if !errors.Is(err, os.ErrDeadlineExceeded) {
			t.Fatalf("read with sniff deadline: got %v, want deadline exceeded", err)
		}
	case <-time.After(time.Second):
		t.Fatal("read did not honor the sniff deadline")
	}

	if got := trackedServer.readDeadlineCalls.Load(); got != 0 {
		t.Fatalf("sniff deadline reached the Snell record stream %d times", got)
	}
	if err := proxied.SetReadDeadline(time.Time{}); err != nil {
		t.Fatalf("clear sniff deadline: %v", err)
	}

	nextWrite := make(chan error, 1)
	go func() {
		_, err := client.Write([]byte("payload"))
		nextWrite <- err
	}()
	payload := make([]byte, 16)
	n, err := proxied.Read(payload)
	if err != nil {
		t.Fatalf("read after sniff timeout: %v", err)
	}
	if got := string(payload[:n]); got != "payload" {
		t.Fatalf("read after sniff timeout: got %q, want %q", got, "payload")
	}
	select {
	case err := <-nextWrite:
		if err != nil {
			t.Fatalf("write next Snell record: %v", err)
		}
	case <-time.After(time.Second):
		t.Fatal("next Snell record write did not finish")
	}
}

var _ constant.Tunnel = (*snellTCPConnCapture)(nil)
