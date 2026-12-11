package tunnel

import (
	"sync/atomic"

	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/sniffer"
	C "github.com/metacubex/mihomo/constant"
)

var androidPrivateDNS atomic.Pointer[sniffer.PrivateDNS]

// UpdateAndroidPrivateDNS is published with the DNS configuration, including
// DNS-only reloads. Empty restores normal routing when strict mode is disabled.
func UpdateAndroidPrivateDNS(host string) {
	androidPrivateDNS.Store(sniffer.NewPrivateDNS(host))
}

func routeAndroidPrivateDNS(conn *N.BufferedConn, metadata *C.Metadata) bool {
	provider := androidPrivateDNS.Load()
	if provider == nil || metadata.Type != C.TUN || metadata.NetWork != C.TCP || metadata.DstPort != 853 {
		return false
	}
	if resolver.IsFakeIP(metadata.DstIP) || !provider.Match(conn, metadata) {
		return false
	}
	// A network/config change may have replaced the provider while reading SNI.
	if provider != androidPrivateDNS.Load() {
		return false
	}
	// The core's own strict DNS client already uses DIRECT. The system's DoT
	// validation must take that same path in rule and global modes, too.
	metadata.SpecialProxy = "DIRECT"
	return true
}
