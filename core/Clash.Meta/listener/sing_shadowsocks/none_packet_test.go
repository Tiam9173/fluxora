package sing_shadowsocks

import (
	"bytes"
	"errors"
	"net"
	"testing"

	shadowsocks "github.com/metacubex/sing-shadowsocks"
	M "github.com/metacubex/sing/common/metadata"
)

type nonePacketRecorder struct {
	net.Conn
	packet []byte
	err    error
	calls  int
}

func (c *nonePacketRecorder) Write(p []byte) (int, error) {
	c.calls++
	if c.err != nil {
		return 0, c.err
	}
	c.packet = append([]byte(nil), p...)
	return len(p), nil
}

// Pins the UDP wire contract of the dependency used by the SS listener.
// No listening socket or network service is started.
func TestNonePacketWriteToSendsDestinationAndPayload(t *testing.T) {
	for _, host := range []string{"192.0.2.1", "2001:db8::1", "example.test"} {
		for _, payload := range [][]byte{nil, []byte("udp-payload")} {
			t.Run(host+"/"+string(payload), func(t *testing.T) {
				recorder := &nonePacketRecorder{}
				conn := shadowsocks.NewNone().DialPacketConn(recorder)
				destination := M.ParseSocksaddrHostPort(host, 53)
				n, err := conn.WriteTo(payload, destination)
				if err != nil || n != len(payload) || recorder.calls != 1 {
					t.Fatalf("WriteTo = (%d, %v), writes = %d", n, err, recorder.calls)
				}
				packet := bytes.NewReader(recorder.packet)
				got, err := M.SocksaddrSerializer.ReadAddrPort(packet)
				if err != nil || got != destination {
					t.Fatalf("destination = %v, %v; want %v", got, err, destination)
				}
				if remaining := recorder.packet[len(recorder.packet)-packet.Len():]; !bytes.Equal(remaining, payload) {
					t.Fatalf("payload = %q, want %q", remaining, payload)
				}
			})
		}
	}
}

func TestNonePacketWriteToPropagatesTransportFailure(t *testing.T) {
	want := errors.New("fixture write failure")
	recorder := &nonePacketRecorder{err: want}
	conn := shadowsocks.NewNone().DialPacketConn(recorder)
	n, err := conn.WriteTo([]byte("payload"), M.ParseSocksaddrHostPort("example.test", 53))
	if n != 0 || !errors.Is(err, want) {
		t.Fatalf("WriteTo = (%d, %v), want (0, %v)", n, err, want)
	}
}
