package sniffer

import (
	"bytes"
	"io"
	"net/netip"
	"testing"

	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"
	"github.com/stretchr/testify/require"
)

type privateDNSFragmentedConn struct{ *chunkedConn }

func (c *privateDNSFragmentedConn) Read(b []byte) (int, error) {
	if len(c.chunks) == 0 {
		return c.chunkedConn.Read(b)
	}
	n := copy(b, c.chunks[0])
	c.chunks[0] = c.chunks[0][n:]
	if len(c.chunks[0]) == 0 {
		c.chunks = c.chunks[1:]
	}
	return n, nil
}

func TestPrivateDNSMatchesOnlyConfiguredTUNTLS(t *testing.T) {
	provider := NewPrivateDNS(" Private.Example. ")
	for _, tc := range []struct {
		name, sni string
		kind      C.Type
		network   C.NetWork
		port      uint16
		special   string
		want      bool
	}{
		{"strict", "private.example", C.TUN, C.TCP, 853, "", true},
		{"case-insensitive", "PRIVATE.EXAMPLE", C.TUN, C.TCP, 853, "", true},
		{"other-host", "other.example", C.TUN, C.TCP, 853, "", false},
		{"hostname-suffix", "private.example.evil.example", C.TUN, C.TCP, 853, "", false},
		{"no-SNI", "", C.TUN, C.TCP, 853, "", false},
		{"UDP", "private.example", C.TUN, C.UDP, 853, "", false},
		{"other-port", "private.example", C.TUN, C.TCP, 443, "", false},
		{"explicit-route", "private.example", C.TUN, C.TCP, 853, "FixedChain", false},
		{"internal", "private.example", C.INNER, C.TCP, 853, "", false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			wire := makeTestTLSRecords(makeTestClientHello(tc.sni, 5000), 21, 38)
			raw := &chunkedConn{t: t, chunks: [][]byte{wire[:3], wire[3:19], wire[19:]}, readErr: io.EOF}
			t.Cleanup(raw.stopTimer)
			conn := N.NewBufferedConn(&privateDNSFragmentedConn{raw})
			metadata := C.Metadata{Type: tc.kind, NetWork: tc.network, DstPort: tc.port,
				DstIP: netip.MustParseAddr("192.0.2.53"), SpecialProxy: tc.special}
			before := metadata
			require.Equal(t, tc.want, provider.Match(conn, &metadata))
			require.Equal(t, before, metadata)
			require.True(t, raw.deadline.IsZero())
			remaining, err := io.ReadAll(conn)
			require.NoError(t, err)
			require.True(t, bytes.Equal(wire, remaining), "TLS bytes were consumed or changed")
		})
	}
}

func TestPrivateDNSFailedAttemptDoesNotSuppressRetry(t *testing.T) {
	provider := NewPrivateDNS("private.example")
	metadata := &C.Metadata{Type: C.TUN, NetWork: C.TCP, DstPort: 853, DstIP: netip.MustParseAddr("192.0.2.53")}
	for i := 0; i < 8; i++ {
		raw := &chunkedConn{t: t, readErr: io.EOF}
		require.False(t, provider.Match(N.NewBufferedConn(raw), metadata))
	}
	wire := makeTestTLSRecords(makeTestClientHello("private.example", 0))
	raw := &chunkedConn{t: t, chunks: [][]byte{wire}}
	t.Cleanup(raw.stopTimer)
	require.True(t, provider.Match(N.NewBufferedConn(raw), metadata))
}

func BenchmarkPrivateDNSUnrelatedTraffic(b *testing.B) {
	provider := NewPrivateDNS("private.example")
	metadata := &C.Metadata{Type: C.TUN, NetWork: C.TCP, DstPort: 443}
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		if provider.Match(nil, metadata) {
			b.Fatal("unrelated connection matched")
		}
	}
}
