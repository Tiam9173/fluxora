package inbound

import (
	"net"
	"net/netip"
	"sync"
	"testing"
)

func TestPrefixPolicyConcurrentReload(t *testing.T) {
	allowed, denied, skip := AllowedIPs(), DisAllowedIPs(), SkipAuthPrefixes()
	t.Cleanup(func() {
		SetAllowedIPs(allowed)
		SetDisAllowedIPs(denied)
		SetSkipAuthPrefixes(skip)
	})
	loopback := netip.MustParsePrefix("127.0.0.0/8")
	SetAllowedIPs([]netip.Prefix{loopback})
	SetDisAllowedIPs(nil)
	SetSkipAuthPrefixes([]netip.Prefix{loopback})
	addr := &net.TCPAddr{IP: net.ParseIP("127.0.0.1"), Port: 12345}
	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		for i := 0; i < 100; i++ {
			SetAllowedIPs([]netip.Prefix{loopback})
			SetDisAllowedIPs(nil)
			SetSkipAuthPrefixes([]netip.Prefix{loopback})
		}
	}()
	go func() {
		defer wg.Done()
		for i := 0; i < 100; i++ {
			if !IsRemoteAddrDisAllowed(addr) || !SkipAuthRemoteAddr(addr) {
				t.Error("unchanged policy rejected loopback during reload")
			}
			_ = AllowedIPs()
			_ = DisAllowedIPs()
			_ = SkipAuthPrefixes()
		}
	}()
	wg.Wait()
	input := []netip.Prefix{loopback}
	SetAllowedIPs(input)
	input[0] = netip.MustParsePrefix("192.0.2.0/24")
	output := AllowedIPs()
	output[0] = input[0]
	if !IsRemoteAddrDisAllowed(addr) {
		t.Fatal("caller modified the live policy through a slice alias")
	}
}
