package dns

import (
	"context"
	"errors"
	"io"
	"net"
	"testing"
	"time"

	D "github.com/miekg/dns"
)

func TestDoTCancelReleasesInFlightSocket(t *testing.T) {
	conn, peer := net.Pipe()
	defer conn.Close()
	defer peer.Close()
	client := &dnsOverTLS{}
	client.connections.PushBack(conn)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	done := make(chan error, 1)
	go func() {
		_, err := client.ExchangeContext(ctx, new(D.Msg).SetQuestion("cancel.test.", D.TypeA))
		done <- err
	}()
	_ = peer.SetDeadline(time.Now().Add(time.Second))
	if _, err := (&D.Conn{Conn: peer}).ReadMsg(); err != nil {
		t.Fatal(err)
	}
	cancel()
	if err := <-done; !errors.Is(err, context.Canceled) {
		t.Fatalf("query error = %v, want canceled", err)
	}
	// The query has reached the peer. Cancellation must release the actual I/O,
	// not just return to the caller while a five-second DNS read is still alive.
	_ = peer.SetReadDeadline(time.Now().Add(250 * time.Millisecond))
	if _, err := peer.Read(make([]byte, 1)); err != io.EOF {
		t.Fatalf("canceled query retained its socket: %v", err)
	}
}

func TestDoTResetDuringExchange(t *testing.T) {
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	conn, peer := net.Pipe()
	defer conn.Close()
	defer peer.Close()
	deadline, _ := ctx.Deadline()
	if err := peer.SetDeadline(deadline); err != nil {
		t.Fatal(err)
	}

	client := &dnsOverTLS{}
	client.connections.PushBack(conn)
	server := &D.Conn{Conn: peer}
	serverErr := make(chan error, 1)
	go func() {
		req, err := server.ReadMsg()
		if err == nil {
			client.ResetConnection()
			err = server.WriteMsg(new(D.Msg).SetReply(req))
		}
		serverErr <- err
	}()

	request := new(D.Msg).SetQuestion("dot-reset.test.", D.TypeAAAA)
	reply, err := client.ExchangeContext(ctx, request)
	if err != nil {
		t.Fatal(err)
	}
	if err := <-serverErr; err != nil {
		t.Fatal(err)
	}
	if !reply.Response || reply.Id != request.Id {
		t.Fatalf("unexpected reply: %v", reply)
	}
	var buf [1]byte
	if _, err := peer.Read(buf[:]); err != io.EOF {
		t.Fatalf("connection active at reset returned to the pool: read error = %v", err)
	}
}
