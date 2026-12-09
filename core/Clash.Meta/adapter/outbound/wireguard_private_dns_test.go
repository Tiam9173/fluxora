package outbound

import (
	"context"
	"net/netip"
	"testing"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
)

type privateDNSFixtureResolver struct {
	resolver.Resolver
	calls int
	ip    netip.Addr
}

func (r *privateDNSFixtureResolver) Invalid() bool { return true }
func (r *privateDNSFixtureResolver) LookupIP(context.Context, string) ([]netip.Addr, error) {
	r.calls++
	return []netip.Addr{r.ip}, nil
}
func (r *privateDNSFixtureResolver) LookupIPv4(ctx context.Context, host string) ([]netip.Addr, error) {
	return r.LookupIP(ctx, host)
}
func (r *privateDNSFixtureResolver) LookupIPv6(ctx context.Context, host string) ([]netip.Addr, error) {
	return r.LookupIP(ctx, host)
}

func TestAdaptersRespectAndroidPrivateDNSAndRestoreRemoteResolver(t *testing.T) {
	previous, strict := resolver.DefaultResolver, resolver.AndroidPrivateDNS.Load()
	t.Cleanup(func() { resolver.DefaultResolver = previous; resolver.AndroidPrivateDNS.Store(strict) })
	provider := &privateDNSFixtureResolver{ip: netip.MustParseAddr("192.0.2.53")}
	remote := &privateDNSFixtureResolver{ip: netip.MustParseAddr("198.51.100.53")}
	resolver.DefaultResolver = provider
	wg := &WireGuard{Base: &Base{}, resolver: remote}
	masque := &Masque{Base: &Base{}, resolver: remote}
	openvpn := &OpenVPN{Base: &Base{}}
	for name, lookup := range map[string]func(context.Context, *C.Metadata) error{
		"wireguard": wg.ResolveUDP,
		"masque":    masque.ResolveUDP,
		"openvpn":   func(ctx context.Context, m *C.Metadata) error { return openvpn.resolveUDP(ctx, m, remote) },
	} {
		t.Run(name, func(t *testing.T) {
			provider.calls, remote.calls = 0, 0
			resolver.AndroidPrivateDNS.Store(true)
			metadata := &C.Metadata{Host: "private-query.example", DstPort: 443}
			if err := lookup(context.Background(), metadata); err != nil {
				t.Fatal(err)
			}
			if metadata.DstIP != provider.ip || provider.calls != 1 || remote.calls != 0 {
				t.Fatalf("adapter bypassed strict provider: provider=%d remote=%d ip=%s", provider.calls, remote.calls, metadata.DstIP)
			}
			resolver.AndroidPrivateDNS.Store(false)
			metadata.DstIP = netip.Addr{}
			if err := lookup(context.Background(), metadata); err != nil {
				t.Fatal(err)
			}
			if metadata.DstIP != remote.ip || remote.calls != 1 {
				t.Fatal("original remote DNS was not restored")
			}
		})
	}
}
