package shadowtls

import (
	"bytes"
	"crypto/hmac"
	"crypto/sha1"
	"io"
	"net"
	"testing"
	"time"
)

type bufferedReadTestConn struct {
	*bytes.Reader
}

func (bufferedReadTestConn) Write(p []byte) (int, error)      { return len(p), nil }
func (bufferedReadTestConn) Close() error                     { return nil }
func (bufferedReadTestConn) LocalAddr() net.Addr              { return testAddr("local") }
func (bufferedReadTestConn) RemoteAddr() net.Addr             { return testAddr("remote") }
func (bufferedReadTestConn) SetDeadline(time.Time) error      { return nil }
func (bufferedReadTestConn) SetReadDeadline(time.Time) error  { return nil }
func (bufferedReadTestConn) SetWriteDeadline(time.Time) error { return nil }

type testAddr string

func (a testAddr) Network() string { return "test" }
func (a testAddr) String() string  { return string(a) }

func TestHashReadConnIncludesBufferedHandshakeBytes(t *testing.T) {
	password := "password"
	flight := bytes.Repeat([]byte("server-handshake-and-session-ticket"), 128)
	conn := newHashReadConn(bufferedReadTestConn{Reader: bytes.NewReader(flight)}, password)

	firstRead := make([]byte, 1)
	if _, err := io.ReadFull(conn, firstRead); err != nil {
		t.Fatal(err)
	}

	want := hmac.New(sha1.New, []byte(password))
	_, _ = want.Write(flight)
	if got := conn.Sum(); !bytes.Equal(got, want.Sum(nil)[:8]) {
		t.Fatalf("HMAC after a short TLS read = %x, want all buffered handshake bytes %x", got, want.Sum(nil)[:8])
	}
}
