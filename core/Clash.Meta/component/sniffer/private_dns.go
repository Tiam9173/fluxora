package sniffer

import (
	"strings"

	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/common/utils"
	C "github.com/metacubex/mihomo/constant"
)

// PrivateDNS identifies the configured Android DoT provider without enabling
// the user's general-purpose sniffer or rewriting the destination address.
// The TLS stream, including certificate verification, remains end to end.
type PrivateDNS struct {
	host       string
	dispatcher Dispatcher
}

func NewPrivateDNS(host string) *PrivateDNS {
	host = strings.TrimSuffix(strings.ToLower(strings.TrimSpace(host)), ".")
	if host == "" || !isValidSniffHost(host) {
		return nil
	}
	return &PrivateDNS{
		host: host,
		dispatcher: Dispatcher{sniffers: []configuredSniffer{{
			Sniffer: &TLSSniffer{BaseSniffer: NewBaseSniffer(
				utils.IntRanges[uint16]{utils.NewRange[uint16](853, 853)}, C.TCP,
			)},
		}}},
	}
}

func (d *PrivateDNS) Match(conn *N.BufferedConn, metadata *C.Metadata) bool {
	if d == nil || metadata.Type != C.TUN || metadata.NetWork != C.TCP ||
		metadata.DstPort != 853 || !metadata.DstIP.IsValid() || metadata.SpecialProxy != "" {
		return false
	}
	// Use the existing bounded, fragmentation-aware TLS parser. Do not cache a
	// failed validation attempt: Android may retry after a network transition.
	host, _, err := d.dispatcher.sniffDomain(conn, metadata)
	return err == nil && strings.EqualFold(strings.TrimSuffix(host, "."), d.host)
}
