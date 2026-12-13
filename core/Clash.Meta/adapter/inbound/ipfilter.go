package inbound

import (
	"net"
	"net/netip"
	"slices"
	"sync"

	C "github.com/metacubex/mihomo/constant"
)

var lanAllowedIPs []netip.Prefix
var lanDisAllowedIPs []netip.Prefix
var prefixesMu sync.RWMutex

func SetAllowedIPs(prefixes []netip.Prefix) {
	prefixesMu.Lock()
	defer prefixesMu.Unlock()
	lanAllowedIPs = slices.Clone(prefixes)
}

func SetDisAllowedIPs(prefixes []netip.Prefix) {
	prefixesMu.Lock()
	defer prefixesMu.Unlock()
	lanDisAllowedIPs = slices.Clone(prefixes)
}

func AllowedIPs() []netip.Prefix {
	prefixesMu.RLock()
	defer prefixesMu.RUnlock()
	return slices.Clone(lanAllowedIPs)
}

func DisAllowedIPs() []netip.Prefix {
	prefixesMu.RLock()
	defer prefixesMu.RUnlock()
	return slices.Clone(lanDisAllowedIPs)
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
