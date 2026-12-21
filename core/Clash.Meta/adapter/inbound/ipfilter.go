package inbound

import (
	"net"
	"net/netip"
	"sync"

	C "github.com/metacubex/mihomo/constant"
)

var lanAllowedIPs []netip.Prefix
var lanDisAllowedIPs []netip.Prefix
var prefixesMu sync.RWMutex

func SetAllowedIPs(prefixes []netip.Prefix) {
	prefixesMu.Lock()
	defer prefixesMu.Unlock()
	lanAllowedIPs = append([]netip.Prefix(nil), prefixes...)
}

func SetDisAllowedIPs(prefixes []netip.Prefix) {
	prefixesMu.Lock()
	defer prefixesMu.Unlock()
	lanDisAllowedIPs = append([]netip.Prefix(nil), prefixes...)
}

func AllowedIPs() []netip.Prefix {
	prefixesMu.RLock()
	defer prefixesMu.RUnlock()
	return append([]netip.Prefix(nil), lanAllowedIPs...)
}

func DisAllowedIPs() []netip.Prefix {
	prefixesMu.RLock()
	defer prefixesMu.RUnlock()
	return append([]netip.Prefix(nil), lanDisAllowedIPs...)
}

func IsRemoteAddrDisAllowed(addr net.Addr) bool {
	m := C.Metadata{}
	if err := m.SetRemoteAddr(addr); err != nil {
		return false
	}
	ipAddr := m.AddrPort().Addr()
	if ipAddr.IsValid() {
		prefixesMu.RLock()
		defer prefixesMu.RUnlock()
		return prefixesContains(lanAllowedIPs, ipAddr) && !prefixesContains(lanDisAllowedIPs, ipAddr)
	}
	return false
}
