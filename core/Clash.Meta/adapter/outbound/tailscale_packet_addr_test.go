//go:build with_gvisor && !no_tailscale

package outbound

import (
	"net/netip"
	"testing"
)

func TestTailscalePacketListenAddrUsesRequestedFamily(t *testing.T) {
	for _, tc := range []struct {
		network string
		want    netip.Addr
	}{
		{network: "udp", want: netip.IPv4Unspecified()},
		{network: "udp4", want: netip.IPv4Unspecified()},
		{network: "udp6", want: netip.IPv6Unspecified()},
	} {
		got := tailscalePacketListenAddr(tc.network)
		if got.Addr() != tc.want || got.Port() != 0 {
			t.Errorf("tailscalePacketListenAddr(%q) = %v, want %v:0", tc.network, got, tc.want)
		}
	}
}
