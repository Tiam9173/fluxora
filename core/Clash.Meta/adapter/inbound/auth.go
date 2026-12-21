package inbound

import (
	"net"
	"net/netip"

	C "github.com/metacubex/mihomo/constant"
)

var skipAuthPrefixes []netip.Prefix

func SetSkipAuthPrefixes(prefixes []netip.Prefix) {
	prefixesMu.Lock()
	defer prefixesMu.Unlock()
	skipAuthPrefixes = append([]netip.Prefix(nil), prefixes...)
}

func SkipAuthPrefixes() []netip.Prefix {
	prefixesMu.RLock()
	defer prefixesMu.RUnlock()
	return append([]netip.Prefix(nil), skipAuthPrefixes...)
}

func SkipAuthRemoteAddr(addr net.Addr) bool {
	m := C.Metadata{}
	if err := m.SetRemoteAddr(addr); err != nil {
		return false
	}
	return skipAuth(m.AddrPort().Addr())
}

func SkipAuthRemoteAddress(addr string) bool {
	m := C.Metadata{}
	if err := m.SetRemoteAddress(addr); err != nil {
		return false
	}
	return skipAuth(m.AddrPort().Addr())
}

func skipAuth(addr netip.Addr) bool {
	prefixesMu.RLock()
	defer prefixesMu.RUnlock()
	return prefixesContains(skipAuthPrefixes, addr)
}
