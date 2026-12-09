//go:build with_gvisor && !no_tailscale && !no_zerotier

package outbound

import (
	"context"
	"net"
	"net/netip"
	"testing"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/dns"
	D "github.com/miekg/dns"
)

type privateDNSOverlayClient struct{ calls int }

func (*privateDNSOverlayClient) Address() string  { return "overlay-fixture" }
func (*privateDNSOverlayClient) ResetConnection() {}
func (c *privateDNSOverlayClient) ExchangeContext(_ context.Context, req *D.Msg) (*D.Msg, error) {
	c.calls++
	reply := new(D.Msg).SetReply(req)
	if req.Question[0].Qtype == D.TypeA {
		reply.Answer = []D.RR{&D.A{Hdr: D.RR_Header{Name: req.Question[0].Name, Rrtype: D.TypeA, Class: D.ClassINET, Ttl: 60}, A: net.IPv4(198, 51, 100, 53)}}
	}
	return reply, nil
}

// Exercise the adapters' actual destination resolution without creating their
// native overlay networks, services or authentication state.
func TestPrivateDNSOverlayAdaptersPreserveProviderAndRestoreRemote(t *testing.T) {
	previous, strict := resolver.DefaultResolver, resolver.AndroidPrivateDNS.Load()
	t.Cleanup(func() { resolver.DefaultResolver = previous; resolver.AndroidPrivateDNS.Store(strict) })
	provider := &privateDNSFixtureResolver{ip: netip.MustParseAddr("192.0.2.53")}
	resolver.DefaultResolver = provider
	for _, name := range []string{"tailscale", "zerotier"} {
		t.Run(name, func(t *testing.T) {
			remote := &privateDNSOverlayClient{}
			dnsResolver := dns.NewResolverFromClient(remote)
			base := &Base{prefer: C.IPv4Only}
			var lookup func(context.Context, *C.Metadata) error
			if name == "tailscale" {
				lookup = (&Tailscale{Base: base, dnsResolver: dnsResolver}).ResolveUDP
			} else {
				lookup = (&ZeroTier{Base: base, resolver: dnsResolver}).ResolveUDP
			}
			provider.calls = 0
			resolver.AndroidPrivateDNS.Store(true)
			metadata := &C.Metadata{Host: "private-query.example", DstPort: 443}
			if err := lookup(context.Background(), metadata); err != nil {
				t.Fatal(err)
			}
			if metadata.DstIP != provider.ip || provider.calls != 1 || remote.calls != 0 {
				t.Fatalf("overlay bypassed strict provider: provider=%d remote=%d ip=%s", provider.calls, remote.calls, metadata.DstIP)
			}
			resolver.AndroidPrivateDNS.Store(false)
			metadata.DstIP = netip.Addr{}
			if err := lookup(context.Background(), metadata); err != nil {
				t.Fatal(err)
			}
			if metadata.DstIP != netip.MustParseAddr("198.51.100.53") || remote.calls != 1 {
				t.Fatal("overlay's original DNS was not restored")
			}
		})
	}
}
