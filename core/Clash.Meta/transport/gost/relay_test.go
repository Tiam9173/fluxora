package gost

import (
	"context"
	"encoding/binary"
	"fmt"
	"io"
	"net"
	"net/netip"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/http"
	"github.com/metacubex/http/httptest"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/transport/vmess"
)

type pipeDialer struct {
	C.Dialer
	conn net.Conn
}

func (d pipeDialer) DialContext(context.Context, string, string) (net.Conn, error) {
	return d.conn, nil
}

func consumeRelayRequest(r io.Reader) error {
	var header [4]byte
	if _, err := io.ReadFull(r, header[:]); err != nil {
		return err
	}
	_, err := io.CopyN(io.Discard, r, int64(binary.BigEndian.Uint16(header[2:])))
	return err
}

// GOST may send its CONNECT response together with the first target response.
// No socket, DNS lookup or external proxy is used in this exchange.
func TestRelayAcceptsDeferredConnectResponse(t *testing.T) {
	for _, network := range []string{"tcp", "udp"} {
		t.Run(network, func(t *testing.T) {
			client, server := net.Pipe()
			t.Cleanup(func() { client.Close(); server.Close() })
			client.SetDeadline(time.Now().Add(2 * time.Second))
			server.SetDeadline(time.Now().Add(2 * time.Second))
			done := make(chan error, 1)
			go func() {
				err := consumeRelayRequest(server)
				if err == nil {
					want := "hello"
					if network == "udp" {
						want = "\x00\x05hello"
					}
					data := make([]byte, len(want))
					_, err = io.ReadFull(server, data)
					if err == nil && string(data) != want {
						err = fmt.Errorf("payload %q, want %q", data, want)
					}
				}
				if err == nil {
					payload := "world"
					if network == "udp" {
						payload = "\x00\x05world\x00\x05again"
					}
					_, err = server.Write(append([]byte{relayVersion1, relayStatusOK, 0, 0}, payload...))
				}
				done <- err
			}()
			d := NewRelayDialer(pipeDialer{conn: client}, &RelayOption{Server: "relay.invalid", Port: 1234})
			if network == "tcp" {
				conn, err := d.DialContext(context.Background(), "tcp", "example.invalid:443")
				if err != nil {
					t.Fatal(err)
				}
				if _, err := conn.Write([]byte("hello")); err != nil {
					t.Fatal(err)
				}
				data := make([]byte, 5)
				if _, err := io.ReadFull(conn, data); err != nil {
					t.Fatal(err)
				}
				if string(data) != "world" {
					t.Fatalf("response = %q", data)
				}
			} else {
				addr := netip.MustParseAddrPort("192.0.2.1:443")
				conn, err := d.ListenPacket(context.Background(), "udp", "", addr)
				if err != nil {
					t.Fatal(err)
				}
				if _, err := conn.WriteTo([]byte("hello"), net.UDPAddrFromAddrPort(addr)); err != nil {
					t.Fatal(err)
				}
				for _, want := range []string{"world", "again"} {
					data := make([]byte, 16)
					n, gotAddr, err := conn.ReadFrom(data)
					if err != nil {
						t.Fatal(err)
					}
					if string(data[:n]) != want || gotAddr.String() != addr.String() {
						t.Fatalf("response = %q from %v", data[:n], gotAddr)
					}
				}
			}
			if err := <-done; err != nil {
				t.Fatal(err)
			}
		})
	}
}

func TestRelayWebSocketDeferredResponse(t *testing.T) {
	for _, path := range []string{"", "/custom"} {
		want := path
		if want == "" {
			want = "/ws"
		}
		t.Run(want, func(t *testing.T) {
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if r.URL.Path != want || r.Header.Get("X-Relay") != "test" {
					http.Error(w, "wrong relay endpoint", http.StatusBadRequest)
					return
				}
				conn, err := vmess.StreamUpgradedWebsocketConn(w, r)
				if err != nil {
					t.Error(err)
					return
				}
				defer conn.Close()
				conn.SetDeadline(time.Now().Add(3 * time.Second))
				if err := consumeRelayRequest(conn); err != nil {
					t.Error(err)
					return
				}
				var payload [4]byte
				if _, err := io.ReadFull(conn, payload[:]); err != nil {
					t.Error(err)
					return
				}
				if _, err := conn.Write(append([]byte{relayVersion1, relayStatusOK, 0, 0}, payload[:]...)); err != nil {
					t.Error(err)
				}
			}))
			defer server.Close()
			client, err := net.DialTimeout("tcp", server.Listener.Addr().String(), 3*time.Second)
			if err != nil {
				t.Fatal(err)
			}
			defer client.Close()
			client.SetDeadline(time.Now().Add(3 * time.Second))
			d := NewRelayDialer(pipeDialer{conn: client}, &RelayOption{
				Server: "relay.invalid", Port: 80, WS: true, WSPath: path,
				WSHeaders: map[string]string{"X-Relay": "test"},
			})
			conn, err := d.DialContext(context.Background(), "tcp", "example.invalid:443")
			if err != nil {
				t.Fatal(err)
			}
			defer conn.Close()
			conn.SetDeadline(time.Now().Add(3 * time.Second))
			if _, err := conn.Write([]byte("ping")); err != nil {
				t.Fatal(err)
			}
			var got [4]byte
			if _, err := io.ReadFull(conn, got[:]); err != nil || string(got[:]) != "ping" {
				t.Fatalf("relay echo %q, err %v", got, err)
			}
		})
	}
}

func TestRelayDeferredResponseRejectsAuthentication(t *testing.T) {
	for _, network := range []string{"tcp", "udp"} {
		t.Run(network, func(t *testing.T) {
			client, server := net.Pipe()
			t.Cleanup(func() { client.Close(); server.Close() })
			client.SetDeadline(time.Now().Add(2 * time.Second))
			server.SetDeadline(time.Now().Add(2 * time.Second))
			go func() {
				defer server.Close()
				if consumeRelayRequest(server) == nil {
					server.Write([]byte{relayVersion1, relayStatusUnauthorized, 0, 0})
				}
			}()
			d := NewRelayDialer(pipeDialer{conn: client}, &RelayOption{Server: "relay.invalid", Port: 1234})
			var read func() error
			if network == "tcp" {
				conn, err := d.DialContext(context.Background(), "tcp", "example.invalid:443")
				if err != nil {
					t.Fatal(err)
				}
				read = func() error { _, err := conn.Read(make([]byte, 8)); return err }
			} else {
				conn, err := d.ListenPacket(context.Background(), "udp", "", netip.MustParseAddrPort("192.0.2.1:443"))
				if err != nil {
					t.Fatal(err)
				}
				read = func() error { _, _, err := conn.ReadFrom(make([]byte, 8)); return err }
			}
			for i := 0; i < 2; i++ {
				if err := read(); err == nil || !strings.Contains(err.Error(), "unauthorized") {
					t.Fatalf("read %d: expected persistent authorization error, got %v", i, err)
				}
			}
		})
	}
}

type halfClosePipe struct {
	net.Conn
	wroteEOF bool
}

func (c *halfClosePipe) CloseWrite() error {
	c.wroteEOF = true
	return nil
}

func TestRelayPreservesHalfCloseAndEmptyRead(t *testing.T) {
	type closeWriter interface{ CloseWrite() error }
	client, server := net.Pipe()
	defer client.Close()
	defer server.Close()
	client.SetDeadline(time.Now().Add(time.Second))
	if _, ok := newRelayConn(client).(closeWriter); ok {
		t.Fatal("must not advertise unsupported half-close")
	}
	base := &halfClosePipe{Conn: client}
	conn := newRelayConn(base)
	if n, err := conn.Read(nil); n != 0 || err != nil {
		t.Fatalf("zero-length read should not consume handshake: %d, %v", n, err)
	}
	if err := conn.(closeWriter).CloseWrite(); err != nil || !base.wroteEOF {
		t.Fatalf("half-close was not forwarded: %v", err)
	}
}
